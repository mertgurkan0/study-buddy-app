import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:stubuddy/core/database/database.dart';
import 'package:stubuddy/features/gamification/data/repositories/gamification_repository.dart';
import 'package:stubuddy/features/gamification/domain/use_cases/record_quiz_result.dart';
import 'package:stubuddy/features/study_sets/data/repositories/study_set_repository.dart';

void main() {
  late AppDatabase database;
  late GamificationRepository repository;
  late StudySetRepository studySetRepository;
  late RecordQuizResult useCase;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = GamificationRepository(database);
    studySetRepository = StudySetRepository(database);
    useCase = RecordQuizResult(repository);
  });

  tearDown(() async {
    await database.close();
  });

  group('RecordQuizResult', () {
    group('calculatePoints', () {
      test('gives 10 XP per correct answer', () {
        expect(RecordQuizResult.calculatePoints(5, 10), equals(50));
        expect(RecordQuizResult.calculatePoints(3, 10), equals(30));
        expect(RecordQuizResult.calculatePoints(10, 10), equals(105));
      });

      test('gives 5 bonus XP for perfect score', () {
        // 10 correct * 10 XP + 5 bonus = 105
        expect(RecordQuizResult.calculatePoints(10, 10), equals(105));
        expect(RecordQuizResult.calculatePoints(5, 5), equals(55));
        expect(RecordQuizResult.calculatePoints(1, 1), equals(15));
      });

      test('no bonus for imperfect score', () {
        expect(RecordQuizResult.calculatePoints(9, 10), equals(90));
        expect(RecordQuizResult.calculatePoints(4, 5), equals(40));
      });

      test('handles zero correct answers', () {
        expect(RecordQuizResult.calculatePoints(0, 10), equals(0));
      });

      test('handles zero total questions', () {
        expect(RecordQuizResult.calculatePoints(0, 0), equals(0));
      });
    });

    group('call', () {
      test('records quiz result and returns summary', () async {
        final studySet = await studySetRepository.create('Test Set');

        final result = await useCase(
          studySetId: studySet.data.id,
          correctAnswers: 8,
          totalQuestions: 10,
        );

        expect(result.isSuccess, isTrue);
        expect(result.data.pointsEarned, equals(80));
        expect(result.data.session.correctAnswers, equals(8));
        expect(result.data.progress.currentStreak, equals(1));
      });

      test('awards bonus points for perfect score', () async {
        final studySet = await studySetRepository.create('Test Set');

        final result = await useCase(
          studySetId: studySet.data.id,
          correctAnswers: 10,
          totalQuestions: 10,
        );

        expect(result.isSuccess, isTrue);
        expect(result.data.pointsEarned, equals(105)); // 100 + 5 bonus
      });

      test('updates total points correctly', () async {
        final studySet = await studySetRepository.create('Test Set');

        await useCase(
          studySetId: studySet.data.id,
          correctAnswers: 5,
          totalQuestions: 10,
        );

        final result = await useCase(
          studySetId: studySet.data.id,
          correctAnswers: 3,
          totalQuestions: 10,
        );

        expect(result.isSuccess, isTrue);
        expect(result.data.progress.totalPoints, equals(80)); // 50 + 30
      });

      test('updates streak', () async {
        final studySet = await studySetRepository.create('Test Set');

        final result = await useCase(
          studySetId: studySet.data.id,
          correctAnswers: 5,
          totalQuestions: 10,
        );

        expect(result.isSuccess, isTrue);
        expect(result.data.progress.currentStreak, equals(1));
        expect(result.data.progress.lastStudyDate, isNotNull);
      });

      test('creates session record', () async {
        final studySet = await studySetRepository.create('Test Set');

        final result = await useCase(
          studySetId: studySet.data.id,
          correctAnswers: 7,
          totalQuestions: 10,
        );

        expect(result.isSuccess, isTrue);
        expect(result.data.session.studySetId, equals(studySet.data.id));
        expect(result.data.session.accuracy, equals(0.7));
      });
    });
  });
}
