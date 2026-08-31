/// Qualitative assessment of GPS accuracy at capture time.
///
/// Use this to decide whether a location fix is good enough for your
/// use case (e.g. survey-grade work may require [high], casual tagging
/// may accept [medium]).
enum GeoQuality {
  /// Horizontal accuracy <= 5 meters.
  high,

  /// Horizontal accuracy <= 15 meters.
  medium,

  /// Horizontal accuracy > 15 meters but a fix was obtained.
  low,

  /// No accuracy value available, or the fix failed.
  invalid;

  /// Evaluates a raw horizontal accuracy (in meters) into a [GeoQuality]
  /// bucket. Pass `null` for [accuracy] if no fix was obtained.
  static GeoQuality evaluate(double? accuracy) {
    if (accuracy == null || accuracy.isNaN || accuracy < 0) {
      return GeoQuality.invalid;
    }
    if (accuracy <= 5) return GeoQuality.high;
    if (accuracy <= 15) return GeoQuality.medium;
    return GeoQuality.low;
  }

  /// Returns true if this quality meets or exceeds [requiredAccuracy]
  /// in meters. Convenience for threshold checks against a raw value.
  static bool meetsThreshold(double? accuracy, double requiredAccuracy) {
    if (accuracy == null || accuracy.isNaN || accuracy < 0) return false;
    return accuracy <= requiredAccuracy;
  }

  /// Human-readable label, useful for UI overlays.
  String get label {
    switch (this) {
      case GeoQuality.high:
        return 'High accuracy';
      case GeoQuality.medium:
        return 'Medium accuracy';
      case GeoQuality.low:
        return 'Low accuracy';
      case GeoQuality.invalid:
        return 'No fix';
    }
  }
}
