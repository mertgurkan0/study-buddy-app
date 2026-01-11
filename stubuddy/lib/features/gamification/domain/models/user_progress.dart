/// Domain model for user progress in the gamification system.
///
/// Represents the user's accumulated points, current streak,
/// and last study date. Maps to the UserProgress database table.
class UserProgress {
  const UserProgress({
    required this.id,
    required this.totalPoints,
    required this.currentStreak,
    this.lastStudyDate,
  });

  /// Creates a default progress instance for new users.
  const UserProgress.initial()
      : id = 0,
        totalPoints = 0,
        currentStreak = 0,
        lastStudyDate = null;

  /// Database primary key.
  final int id;

  /// Total accumulated XP from quiz performance.
  final int totalPoints;

  /// Current consecutive days study streak.
  final int currentStreak;

  /// Date of the last completed study session.
  final DateTime? lastStudyDate;

  /// Creates a copy with updated values.
  UserProgress copyWith({
    int? id,
    int? totalPoints,
    int? currentStreak,
    DateTime? lastStudyDate,
    bool clearLastStudyDate = false,
  }) {
    return UserProgress(
      id: id ?? this.id,
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      lastStudyDate:
          clearLastStudyDate ? null : (lastStudyDate ?? this.lastStudyDate),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserProgress &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          totalPoints == other.totalPoints &&
          currentStreak == other.currentStreak &&
          lastStudyDate == other.lastStudyDate;

  @override
  int get hashCode =>
      id.hashCode ^
      totalPoints.hashCode ^
      currentStreak.hashCode ^
      lastStudyDate.hashCode;

  @override
  String toString() =>
      'UserProgress(id: $id, totalPoints: $totalPoints, currentStreak: $currentStreak, lastStudyDate: $lastStudyDate)';
}
