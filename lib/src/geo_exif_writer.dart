import 'dart:io';
import 'package:image/image.dart' as img;
import 'geo_metadata.dart';

/// Abstraction over EXIF writing so [GeoPhoto] logic can be unit-tested
/// without touching the filesystem.
abstract class GeoExifWriter {
  Future<void> write(
    File imageFile,
    GeoMetadata metadata,
  );
}

/// Default EXIF writer using package:image.
///
/// This implementation is pure Dart and does not require native EXIF
/// plugins such as native_exif.
class DefaultGeoExifWriter implements GeoExifWriter {
  const DefaultGeoExifWriter();

  @override
  Future<void> write(
    File imageFile,
    GeoMetadata metadata,
  ) async {
    final bytes = await imageFile.readAsBytes();

    final image = img.decodeImage(bytes);

    if (image == null) {
      throw FormatException(
        'Could not decode image at ${imageFile.path}',
      );
    }

    final coordinate = metadata.coordinate;

    // Get the GPS IFD.
    final gps = image.exif.gpsIfd;

    // ---------------------------------------------------------------
    // GPS LATITUDE
    // ---------------------------------------------------------------

    gps.gpsLatitude = coordinate.latitude.abs();
    gps.gpsLatitudeRef =
        coordinate.latitude >= 0 ? 'N' : 'S';

    // ---------------------------------------------------------------
    // GPS LONGITUDE
    // ---------------------------------------------------------------

    gps.gpsLongitude = coordinate.longitude.abs();
    gps.gpsLongitudeRef =
        coordinate.longitude >= 0 ? 'E' : 'W';

    // ---------------------------------------------------------------
    // ENCODE IMAGE
    // ---------------------------------------------------------------

    final encoded = img.encodeJpg(image);

    await imageFile.writeAsBytes(
      encoded,
      flush: true,
    );
  }
}