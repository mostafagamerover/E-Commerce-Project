import 'package:flutter_test/flutter_test.dart';
import 'package:stadium_arena_match_booking_app/core/constants/app_constants.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/models/seat_layout_config.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/models/session_model.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/models/show_model.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/models/vendor_notification_model.dart';

void main() {
  group('SeatLayoutConfig', () {
    test('builds 6 rows (5x8 + 1x7 = 47 seats) by default', () {
      final config = SeatLayoutConfig();
      final rows = config.buildSeatRows();

      expect(rows.length, 6);
      expect(rows[0], [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(rows[4], [33, 34, 35, 36, 37, 38, 39, 40]);
      expect(rows[5], [41, 42, 43, 44, 45, 46, 47]);
      expect(rows.expand((r) => r).length, AppConstants.totalSeatsPerSession);
    });

    test('resolves exact row and column positions', () {
      final config = SeatLayoutConfig();

      final first = config.positionOf(1);
      expect(first.rowNumber, 1);
      expect(first.columnNumber, 1);

      final lastRowSecond = config.positionOf(42);
      expect(lastRowSecond.rowNumber, 6);
      expect(lastRowSecond.columnNumber, 2);
      expect(lastRowSecond.formatted, 'Row 6, Seat 2');

      final last = config.positionOf(47);
      expect(last.rowNumber, 6);
      expect(last.columnNumber, 7);
    });

    test('supports custom row arrangements totaling 47 and rejects others', () {
      final custom = SeatLayoutConfig(rowSizes: const [7, 10, 10, 10, 10]);
      expect(custom.rowCount, 5);
      expect(custom.buildSeatRows().last.last, 47);

      expect(
        () => SeatLayoutConfig(rowSizes: const [8, 8, 8, 8, 8]),
        throwsArgumentError,
      );
    });
  });

  group('SessionModel', () {
    test('enforces 47-seat capacity and valid seat keys', () {
      expect(
        () => SessionModel(
          id: 's1',
          showId: 'show1',
          timeLabel: '10:00 AM',
          slotMinutes: 600,
          totalSeats: 40,
        ),
        throwsArgumentError,
      );

      expect(
        () => SessionModel(
          id: 's1',
          showId: 'show1',
          timeLabel: '10:00 AM',
          slotMinutes: 600,
          bookedSeats: {48: 'b1'},
        ),
        throwsRangeError,
      );
    });

    test('computes booked/available counts and round-trips map', () {
      final session = SessionModel(
        id: 's1',
        showId: 'show1',
        timeLabel: '06:00 PM',
        slotMinutes: 18 * 60,
        bookedSeats: {14: 'b2', 3: 'b1', 47: 'b3'},
      );

      expect(session.bookedCount, 3);
      expect(session.availableCount, 44);
      expect(session.bookedSeatNumbers, [3, 14, 47]);
      expect(session.isSeatBooked(14), isTrue);
      expect(session.isSeatBooked(15), isFalse);

      final restored = SessionModel.fromMap('s1', session.toMap());
      expect(restored.timeLabel, '06:00 PM');
      expect(restored.slotMinutes, 18 * 60);
      expect(restored.bookedSeatNumbers, [3, 14, 47]);
      expect(restored.totalSeats, 47);
    });

    test('parses and formats 12-hour time labels', () {
      expect(SessionModel.formatTimeLabel(15, 0), '03:00 PM');
      expect(SessionModel.formatTimeLabel(0, 30), '12:30 AM');
      expect(SessionModel.tryParseTimeLabelToMinutes('10:00 AM'), 600);
      expect(SessionModel.tryParseTimeLabelToMinutes('09:00 PM'), 21 * 60);
    });
  });

  group('ShowModel', () {
    test('validates 1..5 sessions and rejects duplicates', () {
      SessionModel buildSession(String id, String label, int mins) =>
          SessionModel(
            id: id,
            showId: 'show1',
            timeLabel: label,
            slotMinutes: mins,
          );

      expect(
        ShowModel.validateShowInput(
          title: 'Derby Final',
          description: 'Championship match',
          sessions: const [],
        ),
        isNotNull,
      );

      final tooMany = List.generate(
        6,
        (i) => buildSession('s$i', '10:0$i AM', 600 + i),
      );
      expect(
        ShowModel.validateShowInput(
          title: 'Derby Final',
          description: 'Championship match',
          sessions: tooMany,
        ),
        isNotNull,
      );

      final duplicates = [
        buildSession('s1', '10:00 AM', 600),
        buildSession('s2', '10:00 AM', 600),
      ];
      expect(
        ShowModel.validateShowInput(
          title: 'Derby Final',
          description: 'Championship match',
          sessions: duplicates,
        ),
        isNotNull,
      );

      final valid = [
        buildSession('s1', '10:00 AM', 600),
        buildSession('s2', '03:00 PM', 900),
      ];
      expect(
        ShowModel.validateShowInput(
          title: 'Derby Final',
          description: 'Championship match',
          sessions: valid,
        ),
        isNull,
      );
    });

    test('round-trips ShowModel serialization', () {
      final show = ShowModel(
        id: 'show1',
        title: 'Derby Night',
        description: 'Main stadium event',
        imageUrl: 'https://example.com/image.jpg',
        imageStoragePath: 'shows/show1/cover.jpg',
        showDate: DateTime(2026, 12, 15),
        sessionCount: 2,
        createdAt: DateTime(2026, 12, 1, 20, 0),
      );

      final restored = ShowModel.fromMap('show1', show.toMap());
      expect(restored.title, 'Derby Night');
      expect(restored.sessionCount, 2);
      expect(restored.totalCapacity, 94);
      expect(restored.showDate, DateTime(2026, 12, 15));
    });
  });

  group('VendorNotificationModel', () {
    test('formats summary and round-trips map', () {
      final notification = VendorNotificationModel(
        id: 'n1',
        bookingId: 'b1',
        showId: 'show1',
        showTitle: 'Derby Night',
        sessionTime: '06:00 PM',
        seatCount: 3,
        createdAt: DateTime(2026, 12, 1, 21, 0),
      );

      expect(
        notification.summaryMessage,
        '3 seats booked for "Derby Night" (06:00 PM)',
      );

      final restored = VendorNotificationModel.fromMap(
        'n1',
        notification.toMap(),
      );
      expect(restored.showTitle, 'Derby Night');
      expect(restored.seatCount, 3);
      expect(restored.isRead, isFalse);
    });
  });
}
