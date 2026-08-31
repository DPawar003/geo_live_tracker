import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'geo_coordinate.dart';

/// A tamper-evidence signature binding a photo's pixel data to the
/// location and time it was captured.
///
/// This does NOT prove the GPS reading itself wasn't spoofed at capture
/// time (no on-device package can guarantee that). What it DOES prove is
/// that the image bytes and the recorded coordinate/timestamp have not
/// been altered *since* the signature was generated — e.g. after EXIF
/// was stripped, the image was recompressed, or the coordinates were
/// edited by a third party.
class GeoSignature {
  /// SHA-256 hex digest of (coordinate + timestamp + image bytes).
  final String hash;

  final DateTime signedAt;

  const GeoSignature({required this.hash, required this.signedAt});

  /// Generates a signature from raw image bytes and the metadata that
  /// should be bound to them. Call this once, immediately after capture,
  /// before any further processing of the image.
  factory GeoSignature.generate({
    required Uint8List imageBytes,
    required GeoCoordinate coordinate,
    required DateTime timestamp,
  }) {
    final hash = _computeHash(
      imageBytes: imageBytes,
      coordinate: coordinate,
      timestamp: timestamp,
    );
    return GeoSignature(hash: hash, signedAt: timestamp);
  }

  static String _computeHash({
    required Uint8List imageBytes,
    required GeoCoordinate coordinate,
    required DateTime timestamp,
  }) {
    final payloadHeader = utf8.encode(
      '${coordinate.latitude},${coordinate.longitude},'
      '${coordinate.altitude ?? ''},${timestamp.toIso8601String()}',
    );
    final combined = Uint8List(payloadHeader.length + imageBytes.length)
      ..setRange(0, payloadHeader.length, payloadHeader)
      ..setRange(payloadHeader.length, payloadHeader.length + imageBytes.length,
          imageBytes);
    return sha256.convert(combined).toString();
  }

  /// Recomputes the hash from a (possibly modified) image + coordinate and
  /// compares it against the stored [hash]. Returns false if the image
  /// bytes or the coordinate/timestamp were altered after signing.
  bool verify({
    required Uint8List imageBytes,
    required GeoCoordinate coordinate,
  }) {
    final recomputed = _computeHash(
      imageBytes: imageBytes,
      coordinate: coordinate,
      timestamp: signedAt,
    );
    return recomputed == hash;
  }

  Map<String, dynamic> toJson() => {
        'hash': hash,
        'signedAt': signedAt.toIso8601String(),
      };

  factory GeoSignature.fromJson(Map<String, dynamic> json) => GeoSignature(
        hash: json['hash'] as String,
        signedAt: DateTime.parse(json['signedAt'] as String),
      );
}
