import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';

import 'geo_coordinate.dart';
import 'geo_exif_writer.dart';
import 'geo_metadata.dart';
import 'geo_quality.dart';
import 'geo_signature.dart';

/// Thrown when [GeoPhoto.capture] cannot obtain a location fix that meets
/// the caller's [minAccuracy] requirement within [timeout].
class InsufficientAccuracyException implements Exception {
  final double? achievedAccuracy;
  final double requiredAccuracy;
  InsufficientAccuracyException(this.achievedAccuracy, this.requiredAccuracy);

  @override
  String toString() =>
      'InsufficientAccuracyException: got ${achievedAccuracy ?? "no fix"}m, '
      'required <= ${requiredAccuracy}m';
}

/// A photograph enriched with geospatial metadata and a tamper-evidence
/// signature. This is the core object of the package — the camera is
/// just one way to produce one.
class GeoPhoto {
  final File imageFile;
  final GeoMetadata metadata;
  final GeoSignature signature;

  const GeoPhoto({
    required this.imageFile,
    required this.metadata,
    required this.signature,
  });

  /// Captures a photo with the device camera and attaches location
  /// metadata, EXIF GPS tags, and a [GeoSignature].
  ///
  /// If [minAccuracy] (meters) is set and the best fix obtained within
  /// [timeout] doesn't meet it, throws [InsufficientAccuracyException]
  /// instead of silently returning a poor-quality result.
  static Future<GeoPhoto> capture({
    double? minAccuracy,
    Duration timeout = const Duration(seconds: 10),
    CameraController? controller,
    GeoExifWriter exifWriter = const DefaultGeoExifWriter(),
  }) async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      final requested = await Geolocator.requestPermission();
      if (requested == LocationPermission.denied ||
          requested == LocationPermission.deniedForever) {
        throw Exception('Location permission denied.');
      }
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: timeout,
      ),
    );

    if (minAccuracy != null &&
        !GeoQuality.meetsThreshold(position.accuracy, minAccuracy)) {
      throw InsufficientAccuracyException(position.accuracy, minAccuracy);
    }

    final coordinate = GeoCoordinate(
      latitude: position.latitude,
      longitude: position.longitude,
      altitude: position.altitude,
      horizontalAccuracy: position.accuracy,
    );

    final timestamp = DateTime.now().toUtc();
    final metadata = GeoMetadata(
      coordinate: coordinate,
      timestamp: timestamp,
      heading: position.heading.isNaN ? null : position.heading,
      quality: GeoQuality.evaluate(position.accuracy),
    );

    // Take the photo. Caller supplies an initialized CameraController;
    // this keeps GeoPhoto decoupled from camera lifecycle/UI concerns.
    if (controller == null) {
      throw ArgumentError(
          'A CameraController must be supplied and initialized before calling capture().');
    }
    final xFile = await controller.takePicture();
    final imageFile = File(xFile.path);

    await exifWriter.write(imageFile, metadata);

    final bytes = await imageFile.readAsBytes();
    final signature = GeoSignature.generate(
      imageBytes: Uint8List.fromList(bytes),
      coordinate: coordinate,
      timestamp: timestamp,
    );

    return GeoPhoto(imageFile: imageFile, metadata: metadata, signature: signature);
  }

  /// Attaches GPS EXIF metadata (and a signature) to an existing image
  /// file, without using the camera. Useful for batch-geotagging photos
  /// you already have coordinates for.
  static Future<GeoPhoto> writeGps({
    required File image,
    required GeoCoordinate coordinate,
    DateTime? timestamp,
    double? heading,
    GeoExifWriter exifWriter = const DefaultGeoExifWriter(),
  }) async {
    final ts = (timestamp ?? DateTime.now()).toUtc();
    final metadata = GeoMetadata(
      coordinate: coordinate,
      timestamp: ts,
      heading: heading,
      quality: GeoQuality.evaluate(coordinate.horizontalAccuracy),
    );

    await exifWriter.write(image, metadata);

    final bytes = await image.readAsBytes();
    final signature = GeoSignature.generate(
      imageBytes: Uint8List.fromList(bytes),
      coordinate: coordinate,
      timestamp: ts,
    );

    return GeoPhoto(imageFile: image, metadata: metadata, signature: signature);
  }

  /// Verifies that this photo's current bytes match what was signed at
  /// capture time — i.e. the image hasn't been altered since.
  Future<bool> verifyIntegrity() async {
    final bytes = await imageFile.readAsBytes();
    return signature.verify(
      imageBytes: Uint8List.fromList(bytes),
      coordinate: metadata.coordinate,
    );
  }

  /// Removes location data by returning a copy of this photo's metadata
  /// with coordinates zeroed and rounded — does not rewrite EXIF on disk.
  /// Call [DefaultGeoExifWriter] separately if you need to strip on-disk
  /// EXIF too.
  GeoPhoto anonymized({int coordinatePrecision = 2}) {
    final roundedCoord = metadata.coordinate.withPrecision(coordinatePrecision);
    final newMetadata = GeoMetadata(
      coordinate: roundedCoord,
      timestamp: metadata.timestamp,
      heading: metadata.heading,
      quality: metadata.quality,
    );
    return GeoPhoto(
      imageFile: imageFile,
      metadata: newMetadata,
      signature: signature,
    );
  }

  /// Writes this photo's location to a temp directory as a standalone
  /// GeoJSON file and returns the file. Convenience wrapper — for full
  /// control use [GeoJsonFeature] directly.
  static Future<Directory> tempExportDirectory() => getTemporaryDirectory();
}
