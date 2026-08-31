import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:geo_photo/geo_photo.dart';

void main() {
  group('GeoSignature', () {
    const coordinate = GeoCoordinate(latitude: 21.1458, longitude: 79.0882);
    final timestamp = DateTime.utc(2026, 1, 1, 12);
    final imageBytes = Uint8List.fromList([1, 2, 3, 4, 5]);

    test('generate produces a 64-char hex hash', () {
      final sig = GeoSignature.generate(
        imageBytes: imageBytes,
        coordinate: coordinate,
        timestamp: timestamp,
      );
      expect(sig.hash.length, 64);
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(sig.hash), isTrue);
    });

    test('verify returns true for unmodified image and coordinate', () {
      final sig = GeoSignature.generate(
        imageBytes: imageBytes,
        coordinate: coordinate,
        timestamp: timestamp,
      );
      expect(sig.verify(imageBytes: imageBytes, coordinate: coordinate), isTrue);
    });

    test('verify returns false if image bytes changed', () {
      final sig = GeoSignature.generate(
        imageBytes: imageBytes,
        coordinate: coordinate,
        timestamp: timestamp,
      );
      final tampered = Uint8List.fromList([1, 2, 3, 4, 99]);
      expect(sig.verify(imageBytes: tampered, coordinate: coordinate), isFalse);
    });

    test('verify returns false if coordinate changed', () {
      final sig = GeoSignature.generate(
        imageBytes: imageBytes,
        coordinate: coordinate,
        timestamp: timestamp,
      );
      const movedCoordinate = GeoCoordinate(latitude: 0, longitude: 0);
      expect(
        sig.verify(imageBytes: imageBytes, coordinate: movedCoordinate),
        isFalse,
      );
    });

    test('toJson / fromJson round-trip preserves verification', () {
      final sig = GeoSignature.generate(
        imageBytes: imageBytes,
        coordinate: coordinate,
        timestamp: timestamp,
      );
      final restored = GeoSignature.fromJson(sig.toJson());
      expect(
        restored.verify(imageBytes: imageBytes, coordinate: coordinate),
        isTrue,
      );
    });
  });
}
