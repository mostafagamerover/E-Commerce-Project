import 'model_helpers.dart';

/// Represents a booking notification delivered to the vendor.
class VendorNotificationModel {
  const VendorNotificationModel({
    required this.id,
    required this.bookingId,
    required this.showId,
    required this.showTitle,
    required this.sessionTime,
    required this.seatCount,
    required this.createdAt,
    this.isRead = false,
  });

  final String id;
  final String bookingId;
  final String showId;
  final String showTitle;
  final String sessionTime;
  final int seatCount;
  final DateTime createdAt;
  final bool isRead;

  String get summaryMessage {
    final seatWord = seatCount == 1 ? 'seat' : 'seats';
    return '$seatCount $seatWord booked for "$showTitle" ($sessionTime)';
  }

  VendorNotificationModel copyWith({
    String? id,
    String? bookingId,
    String? showId,
    String? showTitle,
    String? sessionTime,
    int? seatCount,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return VendorNotificationModel(
      id: id ?? this.id,
      bookingId: bookingId ?? this.bookingId,
      showId: showId ?? this.showId,
      showTitle: showTitle ?? this.showTitle,
      sessionTime: sessionTime ?? this.sessionTime,
      seatCount: seatCount ?? this.seatCount,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'bookingId': bookingId,
      'showId': showId,
      'showTitle': showTitle,
      'sessionTime': sessionTime,
      'seatCount': seatCount,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isRead': isRead,
    };
  }

  factory VendorNotificationModel.fromMap(
    String id,
    Map<String, dynamic> map,
  ) {
    return VendorNotificationModel(
      id: id,
      bookingId: map['bookingId'] as String? ?? '',
      showId: map['showId'] as String? ?? '',
      showTitle: map['showTitle'] as String? ?? 'Unknown Show',
      sessionTime: map['sessionTime'] as String? ?? '',
      seatCount: (map['seatCount'] as num?)?.toInt() ?? 0,
      createdAt: ModelHelpers.parseDateTime(map['createdAt']),
      isRead: map['isRead'] as bool? ?? false,
    );
  }
}
