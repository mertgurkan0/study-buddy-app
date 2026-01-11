import '../../../../core/utils/result.dart';
import '../../data/repositories/gamification_repository.dart';
import '../models/models.dart';

/// Use case for updating the user's study streak.
///
/// This use case handles the logic for calculating and updating
/// the consecutive days streak based on the last study date.
class UpdateStreak {
  const UpdateStreak(this._repository);

  final GamificationRepository _repository;

  /// Updates the streak based on the current date.
  ///
  /// Returns the updated [UserProgress] with new streak value.
  Future<Result<UserProgress>> call() async {
    return _repository.updateStreak();
  }

  /// Calculates what the new streak would be based on dates.
  ///
  /// This is a pure function for testing the logic without side effects.
  /// - Returns 1 for first-time or missed days
  /// - Returns current streak for same day
  /// - Returns current streak + 1 for consecutive day
  static int calculateStreak({
    required int currentStreak,
    required DateTime? lastStudyDate,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);

    if (lastStudyDate == null) {
      // First time studying
      return 1;
    }

    final lastDate = DateTime(
      lastStudyDate.year,
      lastStudyDate.month,
      lastStudyDate.day,
    );
    final difference = today.difference(lastDate).inDays;

    if (difference == 0) {
      // Already studied today, no change
      return currentStreak;
    } else if (difference == 1) {
      // Studied yesterday, increment streak
      return currentStreak + 1;
    } else {
      // Missed days, reset streak
      return 1;
    }
  }
}
