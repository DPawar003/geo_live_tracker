import 'geo_coordinate.dart';
import 'geo_quality.dart';

/// Full metadata captured alongside a [GeoPhoto] at the moment of capture.
class GeoMetadata {
  final GeoCoordinate coordinate;
  final DateTime timestamp;

  /// Compass heading in degrees (0-360, 0 = North), if available.
  final double? heading;

  final GeoQuality quality;

  const GeoMetadata({
    required this.coordinate,
    required this.timestamp,
    this.heading,
    required this.quality,
  });

  Map<String, dynamic> toJson() => {
        'coordinate': coordinate.toJson(),
        'timestamp': timestamp.toIso8601String(),
        if (heading != null) 'heading': heading,
        'quality': quality.name,
      };

  factory GeoMetadata.fromJson(Map<String, dynamic> json) => GeoMetadata(
        coordinate:
            GeoCoordinate.fromJson(json['coordinate'] as Map<String, dynamic>),
        timestamp: DateTime.parse(json['timestamp'] as String),
        heading: (json['heading'] as num?)?.toDouble(),
        quality: GeoQuality.values.byName(json['quality'] as String),
      );
}
