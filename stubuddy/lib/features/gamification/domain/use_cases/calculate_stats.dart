import '../../../../core/utils/result.dart';
import '../../data/repositories/gamification_repository.dart';
import '../models/models.dart';

/// Use case for calculating aggregated user statistics.
///
/// Computes overall accuracy and totals from all session history.
class CalculateStats {
  const CalculateStats(this._repository);

  final GamificationRepository _repository;

  /// Calculates aggregated statistics from all sessions.
  ///
  /// Returns [UserStats] with overall accuracy and totals.
  Future<Result<UserStats>> call() async {
    return _repository.getStats();
  }

  /// Calculates stats from a list of session records.
  ///
  /// This is a pure function for testing the logic without side effects.
  static UserStats calculateFromSessions(List<SessionRecord> sessions) {
    if (sessions.isEmpty) {
      return const UserStats.empty();
    }

    int totalQuestions = 0;
    int totalCorrect = 0;

    for (final session in sessions) {
      totalQuestions += session.totalQuestions;
      totalCorrect += session.correctAnswers;
    }

    final overallAccuracy =
        totalQuestions > 0 ? totalCorrect / totalQuestions : 0.0;

    return UserStats(
      totalSessions: sessions.length,
      totalQuestionsAnswered: totalQuestions,
      totalCorrectAnswers: totalCorrect,
      overallAccuracy: overallAccuracy,
    );
  }
}
