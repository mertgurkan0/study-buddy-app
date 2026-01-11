/// Domain model for aggregated user statistics.
///
/// Computed from session history to provide overall performance metrics.
class UserStats {
  const UserStats({
    required this.totalSessions,
    required this.totalQuestionsAnswered,
    required this.totalCorrectAnswers,
    required this.overallAccuracy,
  });

  /// Creates empty stats for users with no session history.
  const UserStats.empty()
      : totalSessions = 0,
        totalQuestionsAnswered = 0,
        totalCorrectAnswers = 0,
        overallAccuracy = 0.0;

  /// Total number of completed quiz sessions.
  final int totalSessions;

  /// Total questions answered across all sessions.
  final int totalQuestionsAnswered;

  /// Total correct answers across all sessions.
  final int totalCorrectAnswers;

  /// Overall accuracy percentage (0.0 to 1.0).
  final double overallAccuracy;

  /// Overall accuracy as a percentage (0 to 100).
  int get overallAccuracyPercent => (overallAccuracy * 100).round();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserStats &&
          runtimeType == other.runtimeType &&
          totalSessions == other.totalSessions &&
          totalQuestionsAnswered == other.totalQuestionsAnswered &&
          totalCorrectAnswers == other.totalCorrectAnswers &&
          overallAccuracy == other.overallAccuracy;

  @override
  int get hashCode =>
      totalSessions.hashCode ^
      totalQuestionsAnswered.hashCode ^
      totalCorrectAnswers.hashCode ^
      overallAccuracy.hashCode;

  @override
  String toString() =>
      'UserStats(totalSessions: $totalSessions, totalQuestionsAnswered: $totalQuestionsAnswered, totalCorrectAnswers: $totalCorrectAnswers, overallAccuracy: $overallAccuracy)';
}
