import 'package:flutter_test/flutter_test.dart';
import 'package:geo_photo/geo_photo.dart';

void main() {
  group('GeoQuality.evaluate', () {
    test('returns high for accuracy <= 5m', () {
      expect(GeoQuality.evaluate(3.2), GeoQuality.high);
      expect(GeoQuality.evaluate(5.0), GeoQuality.high);
    });

    test('returns medium for 5m < accuracy <= 15m', () {
      expect(GeoQuality.evaluate(10), GeoQuality.medium);
      expect(GeoQuality.evaluate(15), GeoQuality.medium);
    });

    test('returns low for accuracy > 15m', () {
      expect(GeoQuality.evaluate(45), GeoQuality.low);
    });

    test('returns invalid for null or negative accuracy', () {
      expect(GeoQuality.evaluate(null), GeoQuality.invalid);
      expect(GeoQuality.evaluate(-1), GeoQuality.invalid);
    });
  });

  group('GeoQuality.meetsThreshold', () {
    test('true when accuracy within threshold', () {
      expect(GeoQuality.meetsThreshold(3.2, 5), isTrue);
    });

    test('false when accuracy exceeds threshold', () {
      expect(GeoQuality.meetsThreshold(45, 5), isFalse);
    });

    test('false when accuracy is null', () {
      expect(GeoQuality.meetsThreshold(null, 5), isFalse);
    });
  });
}
