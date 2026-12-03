/// Application-wide constants for the Vendor App.
///
/// Keeping business rules and shared Firestore identifiers in one place makes
/// coordination with the Customer App straightforward and avoids magic numbers.
class AppConstants {
  AppConstants._();

  static const String appTitle = 'Stadium Arena Vendor';

  /// Business rules enforced across both UI and repository layers.
  static const int maxSessionsPerDay = 5;
  static const int totalSeatsPerSession = 47;

  /// Default seat row arrangement: 5 rows of 8 seats + 1 row of 7 seats = 47.
  /// Update this list if the arena seating arrangement changes later.
  static const List<int> defaultSeatRowSizes = <int>[8, 8, 8, 8, 8, 7];

  /// Default suggested daily time slots for quick selection when adding a show.
  static const List<String> defaultSessionTimePresets = <String>[
    '10:00 AM',
    '12:00 PM',
    '03:00 PM',
    '06:00 PM',
    '09:00 PM',
  ];

  /// Shared Firestore collection/subcollection names (pending teammate sign-off).
  static const String showsCollection = 'shows';
  static const String sessionsSubcollection = 'sessions';
  static const String bookingsCollection = 'bookings';
  static const String vendorNotificationsCollection = 'vendor_notifications';

  /// Firebase Storage folder for show cover images.
  static const String showImagesStorageFolder = 'shows';

  /// FCM topic subscribed to by the Vendor App for booking notifications.
  static const String vendorBookingsTopic = 'vendor_bookings';
}
