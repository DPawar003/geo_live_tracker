import 'geo_metadata.dart';

/// Converts [GeoMetadata] (plus an optional image reference) into a
/// GeoJSON Feature map, ready for `jsonEncode` or direct use with
/// QGIS / ArcGIS / PostGIS / GeoServer.
class GeoJsonFeature {
  /// Builds a single GeoJSON Feature for one photo.
  static Map<String, dynamic> fromMetadata(
    GeoMetadata metadata, {
    String? imageName,
    Map<String, dynamic>? extraProperties,
  }) {
    final coord = metadata.coordinate;
    return {
      'type': 'Feature',
      'geometry': {
        'type': 'Point',
        'coordinates': coord.altitude != null
            ? [coord.longitude, coord.latitude, coord.altitude]
            : [coord.longitude, coord.latitude],
      },
      'properties': {
        if (imageName != null) 'image': imageName,
        'timestamp': metadata.timestamp.toIso8601String(),
        if (coord.horizontalAccuracy != null)
          'accuracy': coord.horizontalAccuracy,
        if (metadata.heading != null) 'heading': metadata.heading,
        'quality': metadata.quality.name,
        'crs': coord.crs,
        ...?extraProperties,
      },
    };
  }

  /// Builds a GeoJSON FeatureCollection from multiple (metadata, name)
  /// pairs — e.g. from a [GeoPhotoCollection].
  static Map<String, dynamic> featureCollection(
    List<({GeoMetadata metadata, String? imageName})> items,
  ) {
    return {
      'type': 'FeatureCollection',
      'features': [
        for (final item in items)
          fromMetadata(item.metadata, imageName: item.imageName),
      ],
    };
  }
}
