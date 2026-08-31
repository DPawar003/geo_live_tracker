## 0.1.1

- **Breaking (internal):** removed `native_exif` dependency. EXIF GPS writing
  now uses pure-Dart `package:image` instead of a native Kotlin/Swift plugin.
  This removes one native compilation step from consuming apps and avoids a
  known Kotlin incremental-compiler bug on Windows affecting native plugins.

## 0.1.0

- Initial release.
- `GeoCoordinate`, `GeoMetadata`, `GeoQuality` core data model.
- `GeoPhoto.capture()` with accuracy-aware location locking.
- `GeoPhoto.writeGps()` for geotagging existing images.
- EXIF GPS tag writing (lat/lng/alt/heading/timestamp).
- `GeoJsonFeature` for GeoJSON Feature / FeatureCollection export.
- `GeoSignature` tamper-evidence hashing and verification.
- Coordinate precision reduction for privacy (`withPrecision`, `anonymized`).
