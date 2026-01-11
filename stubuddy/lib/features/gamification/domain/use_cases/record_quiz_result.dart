import '../../../../core/utils/result.dart';
import '../../data/repositories/gamification_repository.dart';
import '../models/models.dart';

/// Use case for recording quiz results and updating gamification data.
///
/// This use case:
/// 1. Calculates points from the quiz result
/// 2. Updates the user's streak
/// 3. Records the session to history
/// 4. Updates the user's total points
class RecordQuizResult {
  const RecordQuizResult(this._repository);

  final GamificationRepository _repository;

  /// Points awarded per correct answer.
  static const int pointsPerCorrect = 10;

  /// Bonus points for a perfect score (100% accuracy).
  static const int perfectScoreBonus = 5;

  /// Records a quiz result and updates all gamification data.
  ///
  /// Returns a [QuizResultSummary] containing the updated progress,
  /// session record, and points earned.
  Future<Result<QuizResultSummary>> call({
    required int studySetId,
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    try {
      // Calculate points
      final pointsEarned = calculatePoints(correctAnswers, totalQuestions);

      // Update streak (must happen before recording session)
      final streakResult = await _repository.updateStreak();
      if (streakResult.isFailure) {
        return Result.failure(streakResult.error);
      }

      // Record the session
      final sessionResult = await _repository.recordSession(
        studySetId: studySetId,
        correctAnswers: correctAnswers,
        totalQuestions: totalQuestions,
      );
      if (sessionResult.isFailure) {
        return Result.failure(sessionResult.error);
      }

      // Update points
      final pointsResult = await _repository.updatePoints(pointsEarned);
      if (pointsResult.isFailure) {
        return Result.failure(pointsResult.error);
      }

      return Result.success(
        QuizResultSummary(
          progress: pointsResult.data,
          session: sessionResult.data,
          pointsEarned: pointsEarned,
        ),
      );
    } catch (e) {
      return Result.failure('Failed to record quiz result: $e');
    }
  }

  /// Calculates points for a quiz result.
  ///
  /// - 10 XP per correct answer
  /// - +5 bonus XP for perfect score (100% accuracy)
  static int calculatePoints(int correct, int total) {
    int points = correct * pointsPerCorrect;
    if (correct == total && total > 0) {
      points += perfectScoreBonus;
    }
    return points;
  }
}

/// Summary of a recorded quiz result.
class QuizResultSummary {
  const QuizResultSummary({
    required this.progress,
    required this.session,
    required this.pointsEarned,
  });

  /// Updated user progress after recording.
  final UserProgress progress;

  /// The recorded session.
  final SessionRecord session;

  /// Points earned from this quiz.
  final int pointsEarned;
}
