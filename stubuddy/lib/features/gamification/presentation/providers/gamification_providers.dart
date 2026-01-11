import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../data/repositories/gamification_repository.dart';
import '../../domain/models/models.dart';
import '../../domain/use_cases/record_quiz_result.dart';

/// Provider for the GamificationRepository.
///
/// Uses the database from the app providers.
final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return GamificationRepository(database);
});

/// Provider for the RecordQuizResult use case.
final recordQuizResultProvider = Provider<RecordQuizResult>((ref) {
  final repository = ref.watch(gamificationRepositoryProvider);
  return RecordQuizResult(repository);
});

/// Provider for user progress state.
///
/// Returns an AsyncValue containing the user's progress data.
final userProgressProvider =
    AsyncNotifierProvider<UserProgressNotifier, UserProgress>(
  UserProgressNotifier.new,
);

/// Notifier for managing user progress state.
class UserProgressNotifier extends AsyncNotifier<UserProgress> {
  @override
  Future<UserProgress> build() async {
    final repository = ref.watch(gamificationRepositoryProvider);
    final result = await repository.getProgress();
    return result.when(
      success: (data) => data,
      failure: (error) => throw Exception(error),
    );
  }

  /// Adds points to the user's total.
  Future<void> addPoints(int points) async {
    final repository = ref.read(gamificationRepositoryProvider);
    final result = await repository.updatePoints(points);
    result.when(
      success: (_) => ref.invalidateSelf(),
      failure: (error) => throw Exception(error),
    );
  }

  /// Updates the study streak.
  Future<void> updateStreak() async {
    final repository = ref.read(gamificationRepositoryProvider);
    final result = await repository.updateStreak();
    result.when(
      success: (_) => ref.invalidateSelf(),
      failure: (error) => throw Exception(error),
    );
  }

  /// Records a quiz result and updates all gamification data.
  Future<QuizResultSummary> recordQuizResult({
    required int studySetId,
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    final useCase = ref.read(recordQuizResultProvider);
    final result = await useCase(
      studySetId: studySetId,
      correctAnswers: correctAnswers,
      totalQuestions: totalQuestions,
    );
    return result.when(
      success: (summary) {
        ref.invalidateSelf();
        // Also invalidate stats and session history
        ref.invalidate(statsProvider);
        ref.invalidate(sessionHistoryProvider);
        return summary;
      },
      failure: (error) => throw Exception(error),
    );
  }
}

/// Provider for the user's total points.
///
/// Derived from userProgressProvider for convenience.
final pointsProvider = Provider<AsyncValue<int>>((ref) {
  return ref.watch(userProgressProvider).whenData((p) => p.totalPoints);
});

/// Provider for the user's current streak.
///
/// Derived from userProgressProvider for convenience.
final streakProvider = Provider<AsyncValue<int>>((ref) {
  return ref.watch(userProgressProvider).whenData((p) => p.currentStreak);
});

/// Provider for aggregated user statistics.
///
/// Returns an AsyncValue containing computed stats from session history.
final statsProvider = AsyncNotifierProvider<StatsNotifier, UserStats>(
  StatsNotifier.new,
);

/// Notifier for managing user statistics.
class StatsNotifier extends AsyncNotifier<UserStats> {
  @override
  Future<UserStats> build() async {
    final repository = ref.watch(gamificationRepositoryProvider);
    final result = await repository.getStats();
    return result.when(
      success: (data) => data,
      failure: (error) => throw Exception(error),
    );
  }
}

/// Provider for session history.
///
/// Returns an AsyncValue containing a list of recent sessions.
final sessionHistoryProvider =
    AsyncNotifierProvider<SessionHistoryNotifier, List<SessionRecord>>(
  SessionHistoryNotifier.new,
);

/// Notifier for managing session history.
class SessionHistoryNotifier extends AsyncNotifier<List<SessionRecord>> {
  @override
  Future<List<SessionRecord>> build() async {
    final repository = ref.watch(gamificationRepositoryProvider);
    final result = await repository.getSessionHistory();
    return result.when(
      success: (data) => data,
      failure: (error) => throw Exception(error),
    );
  }
}

/// Provider for limited session history (for dashboard display).
///
/// Returns the most recent sessions with a configurable limit.
final recentSessionsProvider =
    FutureProvider.family<List<SessionRecord>, int>((ref, limit) async {
  final repository = ref.watch(gamificationRepositoryProvider);
  final result = await repository.getSessionHistory(limit: limit);
  return result.when(
    success: (data) => data,
    failure: (error) => throw Exception(error),
  );
});
