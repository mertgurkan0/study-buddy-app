import 'package:drift/drift.dart';

import '../../../../core/database/database.dart' as db;
import '../../../../core/utils/result.dart';
import '../../domain/models/models.dart';

/// Repository for managing gamification data.
///
/// Provides operations for user progress, session history, and statistics
/// with Result-based error handling.
class GamificationRepository {
  GamificationRepository(this._db);

  final db.AppDatabase _db;

  /// Gets the current user progress.
  ///
  /// If no progress record exists, creates one with default values.
  Future<Result<UserProgress>> getProgress() async {
    try {
      final query = _db.select(_db.userProgress);
      final rows = await query.get();

      if (rows.isEmpty) {
        // Create initial progress record
        final id = await _db.into(_db.userProgress).insert(
              const db.UserProgressCompanion(),
            );
        return Result.success(
          UserProgress(
            id: id,
            totalPoints: 0,
            currentStreak: 0,
            lastStudyDate: null,
          ),
        );
      }

      final row = rows.first;
      return Result.success(_mapToUserProgress(row));
    } catch (e) {
      return Result.failure('Failed to get user progress: $e');
    }
  }

  /// Adds points to the user's total.
  ///
  /// Returns the updated [UserProgress] on success.
  Future<Result<UserProgress>> updatePoints(int points) async {
    try {
      // Get current progress first
      final progressResult = await getProgress();
      if (progressResult.isFailure) {
        return Result.failure(progressResult.error);
      }

      final currentProgress = progressResult.data;
      final newTotal = currentProgress.totalPoints + points;

      await (_db.update(_db.userProgress)
            ..where((t) => t.id.equals(currentProgress.id)))
          .write(
        db.UserProgressCompanion(
          totalPoints: Value(newTotal),
        ),
      );

      return Result.success(currentProgress.copyWith(totalPoints: newTotal));
    } catch (e) {
      return Result.failure('Failed to update points: $e');
    }
  }

  /// Updates the streak based on the last study date.
  ///
  /// Logic:
  /// - First time: streak = 1
  /// - Same day: no change
  /// - Next day: streak += 1
  /// - Missed days: streak = 1 (reset)
  ///
  /// Returns the updated [UserProgress] on success.
  Future<Result<UserProgress>> updateStreak() async {
    try {
      final progressResult = await getProgress();
      if (progressResult.isFailure) {
        return Result.failure(progressResult.error);
      }

      final currentProgress = progressResult.data;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      int newStreak;
      final lastStudyDate = currentProgress.lastStudyDate;

      if (lastStudyDate == null) {
        // First time studying
        newStreak = 1;
      } else {
        final lastDate = DateTime(
          lastStudyDate.year,
          lastStudyDate.month,
          lastStudyDate.day,
        );
        final difference = today.difference(lastDate).inDays;

        if (difference == 0) {
          // Already studied today, no change to streak
          newStreak = currentProgress.currentStreak;
        } else if (difference == 1) {
          // Studied yesterday, increment streak
          newStreak = currentProgress.currentStreak + 1;
        } else {
          // Missed days, reset streak
          newStreak = 1;
        }
      }

      await (_db.update(_db.userProgress)
            ..where((t) => t.id.equals(currentProgress.id)))
          .write(
        db.UserProgressCompanion(
          currentStreak: Value(newStreak),
          lastStudyDate: Value(now),
        ),
      );

      return Result.success(
        currentProgress.copyWith(
          currentStreak: newStreak,
          lastStudyDate: now,
        ),
      );
    } catch (e) {
      return Result.failure('Failed to update streak: $e');
    }
  }

  /// Records a completed quiz session.
  ///
  /// Returns the created [SessionRecord] on success.
  Future<Result<SessionRecord>> recordSession({
    required int studySetId,
    required int correctAnswers,
    required int totalQuestions,
  }) async {
    try {
      final now = DateTime.now();
      final id = await _db.into(_db.sessionHistory).insert(
            db.SessionHistoryCompanion.insert(
              studySetId: studySetId,
              correctAnswers: correctAnswers,
              totalQuestions: totalQuestions,
              completedAt: Value(now),
            ),
          );

      return Result.success(
        SessionRecord(
          id: id,
          studySetId: studySetId,
          completedAt: now,
          correctAnswers: correctAnswers,
          totalQuestions: totalQuestions,
        ),
      );
    } catch (e) {
      return Result.failure('Failed to record session: $e');
    }
  }

  /// Gets session history with optional limit.
  ///
  /// Returns sessions ordered by most recent first (by timestamp and ID).
  Future<Result<List<SessionRecord>>> getSessionHistory({int? limit}) async {
    try {
      final query = _db.select(_db.sessionHistory)
        ..orderBy([
          (t) => OrderingTerm.desc(t.completedAt),
          (t) => OrderingTerm.desc(t.id), // Secondary sort for stable ordering
        ]);
      if (limit != null) {
        query.limit(limit);
      }
      final rows = await query.get();

      return Result.success(rows.map(_mapToSessionRecord).toList());
    } catch (e) {
      return Result.failure('Failed to get session history: $e');
    }
  }

  /// Computes aggregated statistics from all session history.
  ///
  /// Returns [UserStats] with overall accuracy and totals.
  Future<Result<UserStats>> getStats() async {
    try {
      final query = _db.select(_db.sessionHistory);
      final rows = await query.get();

      if (rows.isEmpty) {
        return const Result.success(UserStats.empty());
      }

      final totalSessions = rows.length;
      var totalQuestions = 0;
      var totalCorrect = 0;

      for (final row in rows) {
        totalQuestions += row.totalQuestions;
        totalCorrect += row.correctAnswers;
      }

      final overallAccuracy =
          totalQuestions > 0 ? totalCorrect / totalQuestions : 0.0;

      return Result.success(
        UserStats(
          totalSessions: totalSessions,
          totalQuestionsAnswered: totalQuestions,
          totalCorrectAnswers: totalCorrect,
          overallAccuracy: overallAccuracy,
        ),
      );
    } catch (e) {
      return Result.failure('Failed to get stats: $e');
    }
  }

  UserProgress _mapToUserProgress(db.UserProgressData row) {
    return UserProgress(
      id: row.id,
      totalPoints: row.totalPoints,
      currentStreak: row.currentStreak,
      lastStudyDate: row.lastStudyDate,
    );
  }

  SessionRecord _mapToSessionRecord(db.SessionHistoryData row) {
    return SessionRecord(
      id: row.id,
      studySetId: row.studySetId,
      completedAt: row.completedAt,
      correctAnswers: row.correctAnswers,
      totalQuestions: row.totalQuestions,
    );
  }
}
