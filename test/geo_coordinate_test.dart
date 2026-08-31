import 'package:flutter_test/flutter_test.dart';
import 'package:geo_photo/geo_photo.dart';

void main() {
  group('GeoCoordinate', () {
    test('stores fields correctly', () {
      const coord = GeoCoordinate(
        latitude: 21.1458,
        longitude: 79.0882,
        altitude: 317.4,
        horizontalAccuracy: 3.2,
      );
      expect(coord.latitude, 21.1458);
      expect(coord.longitude, 79.0882);
      expect(coord.crs, 'EPSG:4326');
    });

    test('rejects out-of-range latitude', () {
      expect(
        () => GeoCoordinate(latitude: 91, longitude: 0),
        throwsA(isA<AssertionError>()),
      );
    });

    test('withPrecision rounds coordinates', () {
      const coord = GeoCoordinate(latitude: 21.145823, longitude: 79.088234);
      final rounded = coord.withPrecision(3);
      expect(rounded.latitude, 21.146);
      expect(rounded.longitude, 79.088);
    });

    test('toJson / fromJson round-trip', () {
      const coord = GeoCoordinate(
        latitude: 21.1458,
        longitude: 79.0882,
        altitude: 317.4,
        horizontalAccuracy: 3.2,
      );
      final restored = GeoCoordinate.fromJson(coord.toJson());
      expect(restored, coord);
    });

    test('equality ignores accuracy differences by design of ==', () {
      const a = GeoCoordinate(latitude: 1, longitude: 2, horizontalAccuracy: 5);
      const b = GeoCoordinate(latitude: 1, longitude: 2, horizontalAccuracy: 10);
      // accuracy is intentionally excluded from equality
      expect(a, b);
    });
  });
}
