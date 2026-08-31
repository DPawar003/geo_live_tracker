# geo_photo

A Flutter GIS package for creating, validating, and exporting geospatially
referenced, **tamper-evident** photographs.

Most "GPS camera" packages stop at writing latitude/longitude into EXIF.
`geo_photo` treats the photo as a first-class geospatial feature: it
validates fix quality before capture, exports directly to GeoJSON for
QGIS/ArcGIS/PostGIS, and — uniquely — signs each photo with a SHA-256
hash binding the image bytes to its location and timestamp, so you can
later verify the photo hasn't been altered since capture.

## Features

- 📍 Structured geospatial metadata (lat/lng/altitude/accuracy/heading/CRS)
- ✅ Accuracy-aware capture — reject poor GPS fixes before they happen
- 🗺️ One-line GeoJSON Feature / FeatureCollection export
- 🔏 Built-in tamper-evidence signature (`GeoSignature`)
- 🖼️ Geotag existing images, not just camera captures
- 🔒 Coordinate precision reduction for privacy-conscious sharing

## Install

```yaml
dependencies:
  geo_photo: ^0.1.0
```

## Usage

### Capture with accuracy validation

```dart
import 'package:geo_photo/geo_photo.dart';

final photo = await GeoPhoto.capture(
  controller: myInitializedCameraController,
  minAccuracy: 5.0, // meters — throws InsufficientAccuracyException if not met
);

print(photo.metadata.coordinate);
print(photo.metadata.quality); // GeoQuality.high
```

### Export to GeoJSON

```dart
final feature = GeoJsonFeature.fromMetadata(
  photo.metadata,
  imageName: 'photo_001.jpg',
);
// Feed `feature` directly into QGIS, PostGIS, or any GeoJSON consumer.
```

### Verify a photo hasn't been tampered with

```dart
final isUntouched = await photo.verifyIntegrity();
```

### Geotag an existing image (no camera involved)

```dart
final photo = await GeoPhoto.writeGps(
  image: File('existing_photo.jpg'),
  coordinate: const GeoCoordinate(latitude: 21.1458, longitude: 79.0882),
);
```

### Anonymize before sharing

```dart
final shareable = photo.anonymized(coordinatePrecision: 2); // ~1.1km precision
```

## Roadmap

- v1.1 — richer quality/metadata options
- v1.2 — `GeoPhotoCollection` batch GeoJSON export
- v1.3 — batch geotagging of existing image sets
- v2.0 — UTM/multi-CRS support, heading/pitch/roll, KML/CSV export

## License

MIT
