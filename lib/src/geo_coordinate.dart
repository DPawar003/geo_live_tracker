/// A geospatial coordinate captured or attached to a [GeoPhoto].
///
/// Coordinates are stored in WGS84 (EPSG:4326) by default, which is the
/// native format returned by GPS hardware and the standard for GeoJSON.
class GeoCoordinate {
  /// Latitude in decimal degrees, range -90 to 90.
  final double latitude;

  /// Longitude in decimal degrees, range -180 to 180.
  final double longitude;

  /// Altitude in meters above sea level, if available.
  final double? altitude;

  /// Horizontal accuracy in meters, as reported by the location provider.
  /// Lower is better. Null if unknown.
  final double? horizontalAccuracy;

  /// Coordinate reference system identifier. Defaults to WGS84.
  final String crs;

  const GeoCoordinate({
    required this.latitude,
    required this.longitude,
    this.altitude,
    this.horizontalAccuracy,
    this.crs = 'EPSG:4326',
  }) : assert(latitude >= -90 && latitude <= 90,
            'latitude must be between -90 and 90'),
       assert(longitude >= -180 && longitude <= 180,
            'longitude must be between -180 and 180');

  /// Returns a copy of this coordinate with reduced decimal precision.
  /// Useful for anonymizing exact locations before sharing publicly.
  ///
  /// [decimalPlaces] of 3 gives ~111m precision, 4 gives ~11m, 5 gives ~1.1m.
  GeoCoordinate withPrecision(int decimalPlaces) {
    double round(double value) {
      final factor = _pow10(decimalPlaces);
      return (value * factor).round() / factor;
    }

    return GeoCoordinate(
      latitude: round(latitude),
      longitude: round(longitude),
      altitude: altitude,
      horizontalAccuracy: horizontalAccuracy,
      crs: crs,
    );
  }

  static double _pow10(int n) {
    double result = 1;
    for (var i = 0; i < n; i++) {
      result *= 10;
    }
    return result;
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        if (altitude != null) 'altitude': altitude,
        if (horizontalAccuracy != null) 'horizontalAccuracy': horizontalAccuracy,
        'crs': crs,
      };

  factory GeoCoordinate.fromJson(Map<String, dynamic> json) => GeoCoordinate(
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        altitude: (json['altitude'] as num?)?.toDouble(),
        horizontalAccuracy: (json['horizontalAccuracy'] as num?)?.toDouble(),
        crs: json['crs'] as String? ?? 'EPSG:4326',
      );

  @override
  String toString() =>
      'GeoCoordinate(lat: $latitude, lng: $longitude, alt: $altitude, acc: $horizontalAccuracy)';

  @override
  bool operator ==(Object other) =>
      other is GeoCoordinate &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.altitude == altitude &&
      other.crs == crs;

  @override
  int get hashCode => Object.hash(latitude, longitude, altitude, crs);
}
