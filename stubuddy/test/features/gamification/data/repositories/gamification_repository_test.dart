import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:stubuddy/core/database/database.dart';
import 'package:stubuddy/features/gamification/data/repositories/gamification_repository.dart';
import 'package:stubuddy/features/study_sets/data/repositories/study_set_repository.dart';

void main() {
  late AppDatabase database;
  late GamificationRepository repository;
  late StudySetRepository studySetRepository;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = GamificationRepository(database);
    studySetRepository = StudySetRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('GamificationRepository', () {
    group('getProgress', () {
      test('returns default values for new user', () async {
        final result = await repository.getProgress();

        expect(result.isSuccess, isTrue);
        expect(result.data.totalPoints, equals(0));
        expect(result.data.currentStreak, equals(0));
        expect(result.data.lastStudyDate, isNull);
      });

      test('creates progress record if none exists', () async {
        final result = await repository.getProgress();
        expect(result.isSuccess, isTrue);
        expect(result.data.id, isPositive);
      });

      test('returns same record on subsequent calls', () async {
        final first = await repository.getProgress();
        final second = await repository.getProgress();

        expect(first.data.id, equals(second.data.id));
      });
    });

    group('updatePoints', () {
      test('adds points to total', () async {
        await repository.getProgress(); // Initialize
        final result = await repository.updatePoints(50);

        expect(result.isSuccess, isTrue);
        expect(result.data.totalPoints, equals(50));
      });

      test('accumulates points across multiple updates', () async {
        await repository.getProgress();
        await repository.updatePoints(30);
        final result = await repository.updatePoints(20);

        expect(result.isSuccess, isTrue);
        expect(result.data.totalPoints, equals(50));
      });

      test('persists points after update', () async {
        await repository.getProgress();
        await repository.updatePoints(100);

        final result = await repository.getProgress();
        expect(result.data.totalPoints, equals(100));
      });
    });

    group('updateStreak', () {
      test('sets streak to 1 for first study session', () async {
        final result = await repository.updateStreak();

        expect(result.isSuccess, isTrue);
        expect(result.data.currentStreak, equals(1));
        expect(result.data.lastStudyDate, isNotNull);
      });

      test('keeps streak same for same day', () async {
        await repository.updateStreak();
        final result = await repository.updateStreak();

        expect(result.isSuccess, isTrue);
        expect(result.data.currentStreak, equals(1));
      });

      test('persists last study date', () async {
        await repository.updateStreak();
        final result = await repository.getProgress();

        expect(result.data.lastStudyDate, isNotNull);
        expect(
          result.data.lastStudyDate!
              .isAfter(DateTime.now().subtract(const Duration(seconds: 10))),
          isTrue,
        );
      });
    });

    group('recordSession', () {
      test('creates session record successfully', () async {
        final studySet = await studySetRepository.create('Test Set');

        final result = await repository.recordSession(
          studySetId: studySet.data.id,
          correctAnswers: 8,
          totalQuestions: 10,
        );

        expect(result.isSuccess, isTrue);
        expect(result.data.studySetId, equals(studySet.data.id));
        expect(result.data.correctAnswers, equals(8));
        expect(result.data.totalQuestions, equals(10));
        expect(result.data.completedAt, isNotNull);
      });

      test('calculates accuracy correctly', () async {
        final studySet = await studySetRepository.create('Test Set');

        final result = await repository.recordSession(
          studySetId: studySet.data.id,
          correctAnswers: 8,
          totalQuestions: 10,
        );

        expect(result.data.accuracy, equals(0.8));
        expect(result.data.accuracyPercent, equals(80));
      });

      test('handles zero total questions', () async {
        final studySet = await studySetRepository.create('Test Set');

        final result = await repository.recordSession(
          studySetId: studySet.data.id,
          correctAnswers: 0,
          totalQuestions: 0,
        );

        expect(result.isSuccess, isTrue);
        expect(result.data.accuracy, equals(0.0));
      });
    });

    group('getSessionHistory', () {
      test('returns empty list when no sessions', () async {
        final result = await repository.getSessionHistory();

        expect(result.isSuccess, isTrue);
        expect(result.data, isEmpty);
      });

      test('returns sessions ordered by most recent', () async {
        final studySet = await studySetRepository.create('Test Set');

        await repository.recordSession(
          studySetId: studySet.data.id,
          correctAnswers: 5,
          totalQuestions: 10,
        );
        // Longer delay to ensure different timestamps
        await Future.delayed(const Duration(milliseconds: 100));
        await repository.recordSession(
          studySetId: studySet.data.id,
          correctAnswers: 10,
          totalQuestions: 10,
        );

        final result = await repository.getSessionHistory();

        expect(result.isSuccess, isTrue);
        expect(result.data.length, equals(2));
        // Most recent first - second session (10 correct) should be first
        expect(result.data[0].correctAnswers, equals(10));
        expect(result.data[1].correctAnswers, equals(5));
      });

      test('respects limit parameter', () async {
        final studySet = await studySetRepository.create('Test Set');

        for (int i = 0; i < 5; i++) {
          await repository.recordSession(
            studySetId: studySet.data.id,
            correctAnswers: i,
            totalQuestions: 10,
          );
        }

        final result = await repository.getSessionHistory(limit: 3);

        expect(result.isSuccess, isTrue);
        expect(result.data.length, equals(3));
      });
    });

    group('getStats', () {
      test('returns empty stats when no sessions', () async {
        final result = await repository.getStats();

        expect(result.isSuccess, isTrue);
        expect(result.data.totalSessions, equals(0));
        expect(result.data.totalQuestionsAnswered, equals(0));
        expect(result.data.totalCorrectAnswers, equals(0));
        expect(result.data.overallAccuracy, equals(0.0));
      });

      test('computes stats from single session', () async {
        final studySet = await studySetRepository.create('Test Set');
        await repository.recordSession(
          studySetId: studySet.data.id,
          correctAnswers: 7,
          totalQuestions: 10,
        );

        final result = await repository.getStats();

        expect(result.isSuccess, isTrue);
        expect(result.data.totalSessions, equals(1));
        expect(result.data.totalQuestionsAnswered, equals(10));
        expect(result.data.totalCorrectAnswers, equals(7));
        expect(result.data.overallAccuracy, equals(0.7));
      });

      test('aggregates stats from multiple sessions', () async {
        final studySet = await studySetRepository.create('Test Set');

        await repository.recordSession(
          studySetId: studySet.data.id,
          correctAnswers: 8,
          totalQuestions: 10,
        );
        await repository.recordSession(
          studySetId: studySet.data.id,
          correctAnswers: 6,
          totalQuestions: 10,
        );

        final result = await repository.getStats();

        expect(result.isSuccess, isTrue);
        expect(result.data.totalSessions, equals(2));
        expect(result.data.totalQuestionsAnswered, equals(20));
        expect(result.data.totalCorrectAnswers, equals(14));
        expect(result.data.overallAccuracy, equals(0.7));
        expect(result.data.overallAccuracyPercent, equals(70));
      });
    });
  });
}
