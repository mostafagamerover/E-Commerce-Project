import 'dart:async';

import '../../../core/constants/app_constants.dart';
import '../models/session_model.dart';
import '../models/show_model.dart';
import 'show_repository.dart';

/// Temporary in-memory implementation of [ShowRepository] with sample data.
///
/// Used to build and test the Vendor Dashboard, Show Management, and 47-seat
/// visual layout before wiring Firestore and Firebase Storage.
class InMemoryShowRepository implements ShowRepository {
  InMemoryShowRepository({bool seedSampleData = true}) {
    if (seedSampleData) {
      _seed();
    }
  }

  final List<ShowModel> _shows = [];
  final StreamController<void> _changesController =
      StreamController<void>.broadcast();
  int _idSequence = 100;

  @override
  Stream<List<ShowModel>> watchShows() async* {
    yield _sortedShowsSnapshot();
    await for (final _ in _changesController.stream) {
      yield _sortedShowsSnapshot();
    }
  }

  @override
  Stream<ShowModel?> watchShowById(String showId) async* {
    yield _findShow(showId);
    await for (final _ in _changesController.stream) {
      yield _findShow(showId);
    }
  }

  @override
  Stream<List<SessionModel>> watchSessions(String showId) async* {
    yield _sessionsForShow(showId);
    await for (final _ in _changesController.stream) {
      yield _sessionsForShow(showId);
    }
  }

  @override
  Stream<SessionModel?> watchSession({
    required String showId,
    required String sessionId,
  }) async* {
    yield _findSession(showId, sessionId);
    await for (final _ in _changesController.stream) {
      yield _findSession(showId, sessionId);
    }
  }

  @override
  Future<ShowModel> createShow({
    required String title,
    required String description,
    required DateTime showDate,
    required List<SessionDraft> sessions,
    String? localImagePath,
  }) async {
    final normalizedDate = DateTime(showDate.year, showDate.month, showDate.day);
    final showId = 'show_${_nextId()}';
    final sortedDrafts = [...sessions]
      ..sort((a, b) => a.slotMinutes.compareTo(b.slotMinutes));

    final builtSessions = <SessionModel>[
      for (var i = 0; i < sortedDrafts.length; i++)
        sortedDrafts[i].toSessionModel(
          id: '${showId}_session_${i + 1}',
          showId: showId,
        ),
    ];

    final validationError = ShowModel.validateShowInput(
      title: title,
      description: description,
      sessions: builtSessions,
    );
    if (validationError != null) {
      throw ArgumentError(validationError);
    }

    final newShow = ShowModel(
      id: showId,
      title: title.trim(),
      description: description.trim(),
      imageUrl: localImagePath?.trim() ?? '',
      imageStoragePath: '',
      showDate: normalizedDate,
      sessionCount: builtSessions.length,
      createdAt: DateTime.now(),
      sessions: builtSessions,
    );

    _shows.add(newShow);
    _notifyListeners();
    return newShow;
  }

  @override
  Future<void> deleteShow(String showId) async {
    final index = _shows.indexWhere((show) => show.id == showId);
    if (index == -1) {
      throw StateError('Show "$showId" was not found.');
    }
    _shows.removeAt(index);
    _notifyListeners();
  }

  @override
  void dispose() {
    if (!_changesController.isClosed) {
      _changesController.close();
    }
  }

  List<ShowModel> _sortedShowsSnapshot() {
    final copy = List<ShowModel>.from(_shows)
      ..sort((a, b) => a.showDate.compareTo(b.showDate));
    return List<ShowModel>.unmodifiable(copy);
  }

  ShowModel? _findShow(String showId) {
    for (final show in _shows) {
      if (show.id == showId) return show;
    }
    return null;
  }

  List<SessionModel> _sessionsForShow(String showId) {
    final show = _findShow(showId);
    if (show == null) return const [];
    final sorted = [...show.sessions]
      ..sort((a, b) => a.slotMinutes.compareTo(b.slotMinutes));
    return List<SessionModel>.unmodifiable(sorted);
  }

  SessionModel? _findSession(String showId, String sessionId) {
    for (final session in _sessionsForShow(showId)) {
      if (session.id == sessionId) return session;
    }
    return null;
  }

  void _notifyListeners() {
    if (!_changesController.isClosed) {
      _changesController.add(null);
    }
  }

  int _nextId() => ++_idSequence;

  void _seed() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _shows.addAll([
      ShowModel(
        id: 'show_1',
        title: 'Champions Derby Night',
        description:
            'High-energy floodlit stadium derby featuring top regional squads, '
            'halftime light show, and full arena seating.',
        imageUrl: '',
        imageStoragePath: '',
        showDate: today.add(const Duration(days: 2)),
        sessionCount: 3,
        createdAt: now.subtract(const Duration(days: 2)),
        sessions: [
          SessionModel(
            id: 'show_1_s1',
            showId: 'show_1',
            timeLabel: '10:00 AM',
            slotMinutes: 10 * 60,
            bookedSeats: const {
              1: 'bk_101',
              2: 'bk_101',
              3: 'bk_101',
              12: 'bk_102',
              13: 'bk_102',
              25: 'bk_103',
              41: 'bk_104',
              42: 'bk_104',
            },
          ),
          SessionModel(
            id: 'show_1_s2',
            showId: 'show_1',
            timeLabel: '03:00 PM',
            slotMinutes: 15 * 60,
            bookedSeats: const {
              5: 'bk_105',
              6: 'bk_105',
              17: 'bk_106',
              18: 'bk_106',
              19: 'bk_106',
              20: 'bk_106',
              33: 'bk_107',
              34: 'bk_107',
              45: 'bk_108',
              46: 'bk_108',
              47: 'bk_108',
            },
          ),
          SessionModel(
            id: 'show_1_s3',
            showId: 'show_1',
            timeLabel: '09:00 PM',
            slotMinutes: 21 * 60,
            bookedSeats: const {
              9: 'bk_109',
              10: 'bk_109',
            },
          ),
        ],
      ),
      ShowModel(
        id: 'show_2',
        title: 'Arena Cup Semi-Final',
        description:
            'Knockout semi-final match under the main dome with pre-match '
            'fan zone and acoustic stadium commentary.',
        imageUrl: '',
        imageStoragePath: '',
        showDate: today.add(const Duration(days: 5)),
        sessionCount: 2,
        createdAt: now.subtract(const Duration(days: 1)),
        sessions: [
          SessionModel(
            id: 'show_2_s1',
            showId: 'show_2',
            timeLabel: '12:00 PM',
            slotMinutes: 12 * 60,
            bookedSeats: const {
              7: 'bk_201',
              8: 'bk_201',
              15: 'bk_202',
              16: 'bk_202',
            },
          ),
          SessionModel(
            id: 'show_2_s2',
            showId: 'show_2',
            timeLabel: '06:00 PM',
            slotMinutes: 18 * 60,
            bookedSeats: const {},
          ),
        ],
      ),
      ShowModel(
        id: 'show_3',
        title: 'All-Star Exhibition Match',
        description:
            'Five daily showcase sessions featuring exhibition matches, '
            'skills challenges, and youth academy spotlights.',
        imageUrl: '',
        imageStoragePath: '',
        showDate: today.add(const Duration(days: 9)),
        sessionCount: AppConstants.maxSessionsPerDay,
        createdAt: now,
        sessions: [
          for (var i = 0; i < AppConstants.maxSessionsPerDay; i++)
            SessionModel(
              id: 'show_3_s${i + 1}',
              showId: 'show_3',
              timeLabel: AppConstants.defaultSessionTimePresets[i],
              slotMinutes: SessionModel.tryParseTimeLabelToMinutes(
                AppConstants.defaultSessionTimePresets[i],
              )!,
              bookedSeats: i == 0
                  ? const {21: 'bk_301', 22: 'bk_301', 23: 'bk_301'}
                  : const {},
            ),
        ],
      ),
    ]);
  }
}
