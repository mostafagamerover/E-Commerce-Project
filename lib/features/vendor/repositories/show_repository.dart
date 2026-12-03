import '../models/session_model.dart';
import '../models/show_model.dart';

/// Input payload representing a single daily time slot before persistence.
class SessionDraft {
  const SessionDraft({
    required this.timeLabel,
    required this.slotMinutes,
  });

  final String timeLabel;
  final int slotMinutes;

  SessionModel toSessionModel({
    required String id,
    required String showId,
  }) {
    return SessionModel(
      id: id,
      showId: showId,
      timeLabel: timeLabel,
      slotMinutes: slotMinutes,
    );
  }
}

/// Abstraction for Vendor Show & Session data operations.
///
/// The UI depends only on this interface so we can swap between
/// [InMemoryShowRepository] and a Firestore-backed implementation later
/// without changing screen or widget code.
abstract class ShowRepository {
  /// Emits all shows sorted by show date, including their daily sessions.
  Stream<List<ShowModel>> watchShows();

  /// Emits a single show and its sessions, or `null` if deleted/missing.
  Stream<ShowModel?> watchShowById(String showId);

  /// Emits the ordered list of sessions for [showId].
  Stream<List<SessionModel>> watchSessions(String showId);

  /// Emits live updates for a specific session (including booked seats).
  Stream<SessionModel?> watchSession({
    required String showId,
    required String sessionId,
  });

  /// Creates a new show with 1..5 sessions (each fixed at 47 seats).
  Future<ShowModel> createShow({
    required String title,
    required String description,
    required DateTime showDate,
    required List<SessionDraft> sessions,
    String? localImagePath,
  });

  /// Deletes a show and its sessions.
  Future<void> deleteShow(String showId);

  void dispose();
}
