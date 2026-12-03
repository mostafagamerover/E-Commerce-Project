import '../../../core/constants/app_constants.dart';

/// Represents a single daily session of a show with a fixed capacity of 47 seats.
class SessionModel {
  SessionModel({
    required this.id,
    required this.showId,
    required this.timeLabel,
    required this.slotMinutes,
    this.totalSeats = AppConstants.totalSeatsPerSession,
    Map<int, String> bookedSeats = const {},
  }) : bookedSeats = Map<int, String>.unmodifiable(bookedSeats) {
    if (timeLabel.trim().isEmpty) {
      throw ArgumentError('Session timeLabel cannot be empty.');
    }
    if (slotMinutes < 0 || slotMinutes >= 24 * 60) {
      throw RangeError.range(slotMinutes, 0, 24 * 60 - 1, 'slotMinutes');
    }
    if (totalSeats != AppConstants.totalSeatsPerSession) {
      throw ArgumentError(
        'Session capacity must always be ${AppConstants.totalSeatsPerSession}.',
      );
    }
    for (final seatNumber in this.bookedSeats.keys) {
      if (seatNumber < 1 || seatNumber > totalSeats) {
        throw RangeError.range(seatNumber, 1, totalSeats, 'bookedSeats key');
      }
    }
  }

  final String id;
  final String showId;
  final String timeLabel;

  /// Minutes elapsed since midnight (0..1439) used for chronological sorting.
  final int slotMinutes;
  final int totalSeats;

  /// Maps booked seat numbers (1..47) to the booking document ID.
  final Map<int, String> bookedSeats;

  int get bookedCount => bookedSeats.length;
  int get availableCount => totalSeats - bookedCount;
  double get occupancyRate => totalSeats == 0 ? 0 : bookedCount / totalSeats;

  List<int> get bookedSeatNumbers {
    final numbers = bookedSeats.keys.toList()..sort();
    return numbers;
  }

  bool isSeatBooked(int seatNumber) => bookedSeats.containsKey(seatNumber);

  SessionModel copyWith({
    String? id,
    String? showId,
    String? timeLabel,
    int? slotMinutes,
    Map<int, String>? bookedSeats,
  }) {
    return SessionModel(
      id: id ?? this.id,
      showId: showId ?? this.showId,
      timeLabel: timeLabel ?? this.timeLabel,
      slotMinutes: slotMinutes ?? this.slotMinutes,
      totalSeats: totalSeats,
      bookedSeats: bookedSeats ?? this.bookedSeats,
    );
  }

  Map<String, dynamic> toMap() {
    final serializedSeats = <String, String>{
      for (final entry in bookedSeats.entries) entry.key.toString(): entry.value,
    };
    return <String, dynamic>{
      'showId': showId,
      'timeLabel': timeLabel,
      'slotMinutes': slotMinutes,
      'totalSeats': totalSeats,
      'bookedCount': bookedCount,
      'bookedSeats': serializedSeats,
    };
  }

  factory SessionModel.fromMap(String id, Map<String, dynamic> map) {
    final rawBookedSeats = map['bookedSeats'];
    final parsedBookedSeats = <int, String>{};
    if (rawBookedSeats is Map) {
      for (final entry in rawBookedSeats.entries) {
        final seatNumber = int.tryParse(entry.key.toString());
        final bookingId = entry.value?.toString() ?? '';
        if (seatNumber != null &&
            seatNumber >= 1 &&
            seatNumber <= AppConstants.totalSeatsPerSession &&
            bookingId.isNotEmpty) {
          parsedBookedSeats[seatNumber] = bookingId;
        }
      }
    }

    final timeLabel = (map['timeLabel'] as String? ?? '').trim();
    final slotMinutes =
        (map['slotMinutes'] as num?)?.toInt() ??
        tryParseTimeLabelToMinutes(timeLabel) ??
        0;

    return SessionModel(
      id: id,
      showId: map['showId'] as String? ?? '',
      timeLabel: timeLabel.isEmpty ? '12:00 PM' : timeLabel,
      slotMinutes: slotMinutes.clamp(0, 24 * 60 - 1),
      totalSeats: AppConstants.totalSeatsPerSession,
      bookedSeats: parsedBookedSeats,
    );
  }

  /// Formats 24-hour [hour] (0..23) and [minute] (0..59) to e.g. `03:00 PM`.
  static String formatTimeLabel(int hour, int minute) {
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final hh = hour12.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$hh:$mm $period';
  }

  /// Parses strings like `10:00 AM` or `06:30 PM` into minutes since midnight.
  static int? tryParseTimeLabelToMinutes(String label) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(label.trim());
    if (match == null) return null;

    final rawHour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    final period = match.group(3)!.toUpperCase();
    if (rawHour == null ||
        minute == null ||
        rawHour < 1 ||
        rawHour > 12 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }

    var hour24 = rawHour % 12;
    if (period == 'PM') {
      hour24 += 12;
    }
    return hour24 * 60 + minute;
  }
}
