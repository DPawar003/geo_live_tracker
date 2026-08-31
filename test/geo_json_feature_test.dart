import 'package:flutter_test/flutter_test.dart';
import 'package:geo_photo/geo_photo.dart';

void main() {
  group('GeoJsonFeature', () {
    final metadata = GeoMetadata(
      coordinate: const GeoCoordinate(
        latitude: 21.1458,
        longitude: 79.0882,
        altitude: 317.4,
        horizontalAccuracy: 3.2,
      ),
      timestamp: DateTime.utc(2026, 1, 1, 12),
      heading: 125.5,
      quality: GeoQuality.high,
    );

    test('fromMetadata builds a valid Point Feature', () {
      final feature = GeoJsonFeature.fromMetadata(metadata, imageName: 'photo_001.jpg');

      expect(feature['type'], 'Feature');
      expect(feature['geometry']['type'], 'Point');
      expect(feature['geometry']['coordinates'], [79.0882, 21.1458, 317.4]);
      expect(feature['properties']['image'], 'photo_001.jpg');
      expect(feature['properties']['accuracy'], 3.2);
      expect(feature['properties']['heading'], 125.5);
      expect(feature['properties']['quality'], 'high');
    });

    test('omits altitude from coordinates when null', () {
      final noAlt = GeoMetadata(
        coordinate: const GeoCoordinate(latitude: 1, longitude: 2),
        timestamp: DateTime.utc(2026),
        quality: GeoQuality.invalid,
      );
      final feature = GeoJsonFeature.fromMetadata(noAlt);
      expect(feature['geometry']['coordinates'], [2.0, 1.0]);
    });

    test('featureCollection wraps multiple features', () {
      final collection = GeoJsonFeature.featureCollection([
        (metadata: metadata, imageName: 'a.jpg'),
        (metadata: metadata, imageName: 'b.jpg'),
      ]);
      expect(collection['type'], 'FeatureCollection');
      expect((collection['features'] as List).length, 2);
    });
  });
}
