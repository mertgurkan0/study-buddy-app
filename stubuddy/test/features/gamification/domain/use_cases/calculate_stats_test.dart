import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/gamification/domain/models/models.dart';
import 'package:stubuddy/features/gamification/domain/use_cases/calculate_stats.dart';

void main() {
  group('CalculateStats', () {
    group('calculateFromSessions', () {
      test('returns empty stats for empty session list', () {
        final result = CalculateStats.calculateFromSessions([]);

        expect(result.totalSessions, equals(0));
        expect(result.totalQuestionsAnswered, equals(0));
        expect(result.totalCorrectAnswers, equals(0));
        expect(result.overallAccuracy, equals(0.0));
      });

      test('calculates stats from single session', () {
        final sessions = [
          SessionRecord(
            id: 1,
            studySetId: 1,
            completedAt: DateTime.now(),
            correctAnswers: 7,
            totalQuestions: 10,
          ),
        ];

        final result = CalculateStats.calculateFromSessions(sessions);

        expect(result.totalSessions, equals(1));
        expect(result.totalQuestionsAnswered, equals(10));
        expect(result.totalCorrectAnswers, equals(7));
        expect(result.overallAccuracy, equals(0.7));
        expect(result.overallAccuracyPercent, equals(70));
      });

      test('aggregates stats from multiple sessions', () {
        final sessions = [
          SessionRecord(
            id: 1,
            studySetId: 1,
            completedAt: DateTime.now(),
            correctAnswers: 8,
            totalQuestions: 10,
          ),
          SessionRecord(
            id: 2,
            studySetId: 1,
            completedAt: DateTime.now(),
            correctAnswers: 6,
            totalQuestions: 10,
          ),
          SessionRecord(
            id: 3,
            studySetId: 2,
            completedAt: DateTime.now(),
            correctAnswers: 10,
            totalQuestions: 10,
          ),
        ];

        final result = CalculateStats.calculateFromSessions(sessions);

        expect(result.totalSessions, equals(3));
        expect(result.totalQuestionsAnswered, equals(30));
        expect(result.totalCorrectAnswers, equals(24));
        expect(result.overallAccuracy, equals(0.8));
      });

      test('handles sessions with different question counts', () {
        final sessions = [
          SessionRecord(
            id: 1,
            studySetId: 1,
            completedAt: DateTime.now(),
            correctAnswers: 5,
            totalQuestions: 5,
          ),
          SessionRecord(
            id: 2,
            studySetId: 2,
            completedAt: DateTime.now(),
            correctAnswers: 15,
            totalQuestions: 20,
          ),
        ];

        final result = CalculateStats.calculateFromSessions(sessions);

        expect(result.totalSessions, equals(2));
        expect(result.totalQuestionsAnswered, equals(25));
        expect(result.totalCorrectAnswers, equals(20));
        expect(result.overallAccuracy, equals(0.8));
      });

      test('handles all perfect sessions', () {
        final sessions = [
          SessionRecord(
            id: 1,
            studySetId: 1,
            completedAt: DateTime.now(),
            correctAnswers: 10,
            totalQuestions: 10,
          ),
          SessionRecord(
            id: 2,
            studySetId: 1,
            completedAt: DateTime.now(),
            correctAnswers: 5,
            totalQuestions: 5,
          ),
        ];

        final result = CalculateStats.calculateFromSessions(sessions);

        expect(result.overallAccuracy, equals(1.0));
        expect(result.overallAccuracyPercent, equals(100));
      });

      test('handles all zero correct answers', () {
        final sessions = [
          SessionRecord(
            id: 1,
            studySetId: 1,
            completedAt: DateTime.now(),
            correctAnswers: 0,
            totalQuestions: 10,
          ),
          SessionRecord(
            id: 2,
            studySetId: 1,
            completedAt: DateTime.now(),
            correctAnswers: 0,
            totalQuestions: 5,
          ),
        ];

        final result = CalculateStats.calculateFromSessions(sessions);

        expect(result.totalCorrectAnswers, equals(0));
        expect(result.overallAccuracy, equals(0.0));
      });
    });
  });
}
