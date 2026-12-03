import '../../../core/constants/app_constants.dart';
import 'model_helpers.dart';
import 'session_model.dart';

/// Represents a show managed by the vendor, with 1..5 daily sessions.
class ShowModel {
  ShowModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.imageStoragePath,
    required this.showDate,
    required this.sessionCount,
    required this.createdAt,
    List<SessionModel> sessions = const [],
  }) : sessions = List<SessionModel>.unmodifiable(sessions) {
    if (sessionCount < 1 || sessionCount > AppConstants.maxSessionsPerDay) {
      throw RangeError.range(
        sessionCount,
        1,
        AppConstants.maxSessionsPerDay,
        'sessionCount',
      );
    }
    if (this.sessions.length > AppConstants.maxSessionsPerDay) {
      throw ArgumentError(
        'A show cannot have more than ${AppConstants.maxSessionsPerDay} '
        'sessions per day.',
      );
    }
  }

  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final String imageStoragePath;
  final DateTime showDate;
  final int sessionCount;
  final DateTime createdAt;

  /// Populated when loading the show's sessions subcollection.
  final List<SessionModel> sessions;

  int get totalCapacity => sessionCount * AppConstants.totalSeatsPerSession;

  int get totalBookedSeats =>
      sessions.fold<int>(0, (sum, session) => sum + session.bookedCount);

  /// Validates user input before creating a show. Returns an error string or null.
  static String? validateShowInput({
    required String title,
    required String description,
    required List<SessionModel> sessions,
  }) {
    if (title.trim().isEmpty) {
      return 'Show title is required.';
    }
    if (description.trim().isEmpty) {
      return 'Show description is required.';
    }
    if (sessions.isEmpty) {
      return 'Please add at least 1 session time.';
    }
    if (sessions.length > AppConstants.maxSessionsPerDay) {
      return 'Maximum ${AppConstants.maxSessionsPerDay} sessions allowed per day.';
    }
    final uniqueSlots = sessions.map((s) => s.slotMinutes).toSet();
    if (uniqueSlots.length != sessions.length) {
      return 'Duplicate session times are not allowed.';
    }
    return null;
  }

  ShowModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? imageStoragePath,
    DateTime? showDate,
    int? sessionCount,
    DateTime? createdAt,
    List<SessionModel>? sessions,
  }) {
    return ShowModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      imageStoragePath: imageStoragePath ?? this.imageStoragePath,
      showDate: showDate ?? this.showDate,
      sessionCount: sessionCount ?? this.sessionCount,
      createdAt: createdAt ?? this.createdAt,
      sessions: sessions ?? this.sessions,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title.trim(),
      'description': description.trim(),
      'imageUrl': imageUrl,
      'imageStoragePath': imageStoragePath,
      'showDate': showDate.millisecondsSinceEpoch,
      'sessionCount': sessionCount,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory ShowModel.fromMap(
    String id,
    Map<String, dynamic> map, {
    List<SessionModel> sessions = const [],
  }) {
    final rawCount = (map['sessionCount'] as num?)?.toInt() ?? 1;
    final clampedCount = rawCount.clamp(1, AppConstants.maxSessionsPerDay);

    return ShowModel(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      imageStoragePath: map['imageStoragePath'] as String? ?? '',
      showDate: ModelHelpers.parseDateTime(map['showDate']),
      sessionCount: clampedCount,
      createdAt: ModelHelpers.parseDateTime(map['createdAt']),
      sessions: sessions,
    );
  }
}
