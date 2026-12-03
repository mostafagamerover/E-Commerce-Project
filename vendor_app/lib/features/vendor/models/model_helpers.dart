/// Shared parsing helpers for Vendor domain models.
class ModelHelpers {
  ModelHelpers._();

  /// Parses a timestamp value stored as [DateTime], epoch milliseconds [int],
  /// ISO-8601 [String], or a Firestore Timestamp-like object with `toDate()`.
  static DateTime parseDateTime(dynamic value, {DateTime? fallback}) {
    if (value is DateTime) {
      return value;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }
    if (value != null) {
      try {
        // Supports Firestore Timestamp without coupling models to cloud_firestore.
        final dynamic converted = (value as dynamic).toDate();
        if (converted is DateTime) {
          return converted;
        }
      } catch (_) {
        // Ignore and fall back below.
      }
    }
    return fallback ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
}
