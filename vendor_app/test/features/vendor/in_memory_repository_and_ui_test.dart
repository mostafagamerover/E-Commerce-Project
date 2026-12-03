import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stadium_arena_match_booking_app/core/constants/app_constants.dart';
import 'package:stadium_arena_match_booking_app/core/theme/app_theme.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/repositories/in_memory_show_repository.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/repositories/show_repository.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/screens/add_show_screen.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/screens/seat_management_screen.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/screens/show_list_screen.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/screens/vendor_dashboard_screen.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/services/image_picker_service.dart';
import 'package:stadium_arena_match_booking_app/features/vendor/widgets/seat_layout_grid.dart';

class _FakeImagePickerService implements ImagePickerService {
  ShowImageSource? lastSource;

  @override
  Future<String?> pickImage(ShowImageSource source) async {
    lastSource = source;
    return null;
  }
}

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: AppTheme.lightTheme,
    home: child,
  );
}

void main() {
  group('InMemoryShowRepository', () {
    test('seeds sample shows with 47 seats per session', () async {
      final repo = InMemoryShowRepository();
      addTearDown(repo.dispose);

      final shows = await repo.watchShows().first;
      expect(shows.length, 3);
      for (final show in shows) {
        expect(show.sessions.length, show.sessionCount);
        for (final session in show.sessions) {
          expect(session.totalSeats, AppConstants.totalSeatsPerSession);
        }
      }
    });

    test('creates and deletes a show and notifies streams', () async {
      final repo = InMemoryShowRepository(seedSampleData: false);
      addTearDown(repo.dispose);

      final created = await repo.createShow(
        title: 'Finals Match',
        description: 'Grand finale at the main stadium',
        showDate: DateTime(2026, 12, 20),
        sessions: const [
          SessionDraft(timeLabel: '10:00 AM', slotMinutes: 600),
          SessionDraft(timeLabel: '06:00 PM', slotMinutes: 1080),
        ],
      );

      var shows = await repo.watchShows().first;
      expect(shows.length, 1);
      expect(shows.first.id, created.id);
      expect(shows.first.sessions.length, 2);

      await repo.deleteShow(created.id);
      shows = await repo.watchShows().first;
      expect(shows, isEmpty);
    });

    test('rejects creating more than 5 sessions per day', () async {
      final repo = InMemoryShowRepository(seedSampleData: false);
      addTearDown(repo.dispose);

      final sixDrafts = List.generate(
        6,
        (i) => SessionDraft(timeLabel: '0${i + 1}:00 PM', slotMinutes: 780 + i),
      );

      expect(
        () => repo.createShow(
          title: 'Overflow Show',
          description: 'Too many slots',
          showDate: DateTime(2026, 12, 20),
          sessions: sixDrafts,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Vendor UI Screens', () {
    testWidgets('Dashboard navigates to Show Details and Seat Management', (
      tester,
    ) async {
      final repo = InMemoryShowRepository();
      final picker = _FakeImagePickerService();
      addTearDown(repo.dispose);

      await tester.pumpWidget(
        _wrapWithApp(
          VendorDashboardScreen(
            showRepository: repo,
            imagePickerService: picker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Total Shows'), findsOneWidget);
      expect(find.text('Champions Derby Night'), findsOneWidget);

      await tester.tap(find.text('Champions Derby Night'));
      await tester.pumpAndSettle();

      expect(find.text('Select a Session to Manage Seats'), findsOneWidget);
      expect(find.text('10:00 AM'), findsOneWidget);

      await tester.ensureVisible(find.text('10:00 AM'));
      await tester.tap(find.text('10:00 AM'));
      await tester.pumpAndSettle();

      expect(find.text('Seat Management'), findsOneWidget);
      expect(find.text('ARENA / FIELD SIDE'), findsOneWidget);
      // Verify all 47 seats are rendered inside SeatLayoutGrid.
      final seatGrid = find.byType(SeatLayoutGrid);
      for (var seat = 1; seat <= 47; seat++) {
        expect(
          find.descendant(of: seatGrid, matching: find.text('$seat')),
          findsOneWidget,
        );
      }
      expect(find.textContaining('Seat #42 (Row 6, Seat 2)'), findsOneWidget);
    });

    testWidgets('ShowListScreen filters shows by search query', (tester) async {
      final repo = InMemoryShowRepository();
      final picker = _FakeImagePickerService();
      addTearDown(repo.dispose);

      await tester.pumpWidget(
        _wrapWithApp(
          ShowListScreen(
            showRepository: repo,
            imagePickerService: picker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Champions Derby Night'), findsOneWidget);
      expect(find.text('Arena Cup Semi-Final'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Semi-Final');
      await tester.pumpAndSettle();

      expect(find.text('Arena Cup Semi-Final'), findsOneWidget);
      expect(find.text('Champions Derby Night'), findsNothing);
    });

    testWidgets(
      'AddShowScreen triggers Gallery/Camera and creates a show',
      (tester) async {
        final repo = InMemoryShowRepository(seedSampleData: false);
        final picker = _FakeImagePickerService();
        addTearDown(repo.dispose);

        await tester.pumpWidget(
          _wrapWithApp(
            AddShowScreen(
              showRepository: repo,
              imagePickerService: picker,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Gallery'));
        await tester.pump();
        expect(picker.lastSource, ShowImageSource.gallery);

        await tester.tap(find.text('Camera'));
        await tester.pump();
        expect(picker.lastSource, ShowImageSource.camera);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Show Title'),
          'Weekend Cup',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Description'),
          'Exciting stadium match for all fans.',
        );

        await tester.ensureVisible(find.text('10:00 AM'));
        await tester.tap(find.text('10:00 AM'));
        await tester.pump();
        await tester.ensureVisible(find.text('06:00 PM'));
        await tester.tap(find.text('06:00 PM'));
        await tester.pump();

        await tester.ensureVisible(find.text('Create Show'));
        await tester.tap(find.text('Create Show'));
        await tester.pumpAndSettle();

        final shows = await repo.watchShows().first;
        expect(shows.length, 1);
        expect(shows.first.title, 'Weekend Cup');
        expect(shows.first.sessionCount, 2);
      },
    );

    testWidgets('SeatManagementScreen switches between sessions', (
      tester,
    ) async {
      final repo = InMemoryShowRepository();
      addTearDown(repo.dispose);

      await tester.pumpWidget(
        _wrapWithApp(
          SeatManagementScreen(
            showId: 'show_1',
            showTitle: 'Champions Derby Night',
            initialSessionId: 'show_1_s1',
            showRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Booked Seat Positions (8)'), findsOneWidget);

      await tester.tap(find.text('03:00 PM (11/47)'));
      await tester.pumpAndSettle();

      expect(find.text('Booked Seat Positions (11)'), findsOneWidget);
      expect(find.textContaining('Seat #47 (Row 6, Seat 7)'), findsOneWidget);
    });
  });
}
