import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/core/database/database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    // Use in-memory database for tests
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('AppDatabase', () {
    test('opens successfully', () {
      expect(database, isNotNull);
      expect(database.schemaVersion, equals(1));
    });
  });

  group('StudySets table', () {
    test('can insert and query study set', () async {
      // Insert a study set
      final id = await database.into(database.studySets).insert(
            StudySetsCompanion.insert(title: 'Test Study Set'),
          );

      expect(id, greaterThan(0));

      // Query the study set
      final studySet = await (database.select(database.studySets)
            ..where((t) => t.id.equals(id)))
          .getSingle();

      expect(studySet.title, equals('Test Study Set'));
      expect(studySet.createdAt, isNotNull);
      expect(studySet.updatedAt, isNotNull);
    });

    test('can update study set', () async {
      // Insert
      final id = await database.into(database.studySets).insert(
            StudySetsCompanion.insert(title: 'Original Title'),
          );

      // Update
      await (database.update(database.studySets)
            ..where((t) => t.id.equals(id)))
          .write(const StudySetsCompanion(title: Value('Updated Title')));

      // Verify
      final studySet = await (database.select(database.studySets)
            ..where((t) => t.id.equals(id)))
          .getSingle();

      expect(studySet.title, equals('Updated Title'));
    });

    test('can delete study set', () async {
      // Insert
      final id = await database.into(database.studySets).insert(
            StudySetsCompanion.insert(title: 'To Delete'),
          );

      // Delete
      await (database.delete(database.studySets)
            ..where((t) => t.id.equals(id)))
          .go();

      // Verify deleted
      final results = await (database.select(database.studySets)
            ..where((t) => t.id.equals(id)))
          .get();

      expect(results, isEmpty);
    });
  });

  group('StudyItems table', () {
    test('can insert and query study item', () async {
      // First create a study set
      final studySetId = await database.into(database.studySets).insert(
            StudySetsCompanion.insert(title: 'Vocabulary'),
          );

      // Insert a study item
      final itemId = await database.into(database.studyItems).insert(
            StudyItemsCompanion.insert(
              studySetId: studySetId,
              term: 'Hello',
              definition: 'A greeting',
            ),
          );

      expect(itemId, greaterThan(0));

      // Query the study item
      final item = await (database.select(database.studyItems)
            ..where((t) => t.id.equals(itemId)))
          .getSingle();

      expect(item.term, equals('Hello'));
      expect(item.definition, equals('A greeting'));
      expect(item.isFavorite, isFalse);
      expect(item.correctCount, equals(0));
      expect(item.incorrectCount, equals(0));
    });

    test('can mark item as favorite', () async {
      final studySetId = await database.into(database.studySets).insert(
            StudySetsCompanion.insert(title: 'Test Set'),
          );

      final itemId = await database.into(database.studyItems).insert(
            StudyItemsCompanion.insert(
              studySetId: studySetId,
              term: 'Test Term',
              definition: 'Test Definition',
            ),
          );

      // Mark as favorite
      await (database.update(database.studyItems)
            ..where((t) => t.id.equals(itemId)))
          .write(const StudyItemsCompanion(isFavorite: Value(true)));

      final item = await (database.select(database.studyItems)
            ..where((t) => t.id.equals(itemId)))
          .getSingle();

      expect(item.isFavorite, isTrue);
    });

    test('can update correct/incorrect counts', () async {
      final studySetId = await database.into(database.studySets).insert(
            StudySetsCompanion.insert(title: 'Quiz Set'),
          );

      final itemId = await database.into(database.studyItems).insert(
            StudyItemsCompanion.insert(
              studySetId: studySetId,
              term: 'Question',
              definition: 'Answer',
            ),
          );

      // Update counts
      await (database.update(database.studyItems)
            ..where((t) => t.id.equals(itemId)))
          .write(
        const StudyItemsCompanion(
          correctCount: Value(3),
          incorrectCount: Value(1),
        ),
      );

      final item = await (database.select(database.studyItems)
            ..where((t) => t.id.equals(itemId)))
          .getSingle();

      expect(item.correctCount, equals(3));
      expect(item.incorrectCount, equals(1));
    });
  });

  group('UserProgress table', () {
    test('can insert and query user progress', () async {
      final id = await database.into(database.userProgress).insert(
            UserProgressCompanion.insert(),
          );

      expect(id, greaterThan(0));

      final progress = await (database.select(database.userProgress)
            ..where((t) => t.id.equals(id)))
          .getSingle();

      expect(progress.totalPoints, equals(0));
      expect(progress.currentStreak, equals(0));
      expect(progress.lastStudyDate, isNull);
    });

    test('can update points and streak', () async {
      final id = await database.into(database.userProgress).insert(
            UserProgressCompanion.insert(),
          );

      final now = DateTime.now();

      await (database.update(database.userProgress)
            ..where((t) => t.id.equals(id)))
          .write(
        UserProgressCompanion(
          totalPoints: const Value(150),
          currentStreak: const Value(7),
          lastStudyDate: Value(now),
        ),
      );

      final progress = await (database.select(database.userProgress)
            ..where((t) => t.id.equals(id)))
          .getSingle();

      expect(progress.totalPoints, equals(150));
      expect(progress.currentStreak, equals(7));
      expect(progress.lastStudyDate, isNotNull);
    });
  });

  group('SessionHistory table', () {
    test('can insert and query session history', () async {
      // First create a study set
      final studySetId = await database.into(database.studySets).insert(
            StudySetsCompanion.insert(title: 'Quiz Set'),
          );

      // Insert a session
      final sessionId = await database.into(database.sessionHistory).insert(
            SessionHistoryCompanion.insert(
              studySetId: studySetId,
              correctAnswers: 8,
              totalQuestions: 10,
            ),
          );

      expect(sessionId, greaterThan(0));

      // Query the session
      final session = await (database.select(database.sessionHistory)
            ..where((t) => t.id.equals(sessionId)))
          .getSingle();

      expect(session.studySetId, equals(studySetId));
      expect(session.correctAnswers, equals(8));
      expect(session.totalQuestions, equals(10));
      expect(session.completedAt, isNotNull);
    });

    test('can query sessions by study set', () async {
      final studySetId = await database.into(database.studySets).insert(
            StudySetsCompanion.insert(title: 'History Set'),
          );

      // Insert multiple sessions
      await database.into(database.sessionHistory).insert(
            SessionHistoryCompanion.insert(
              studySetId: studySetId,
              correctAnswers: 5,
              totalQuestions: 10,
            ),
          );
      await database.into(database.sessionHistory).insert(
            SessionHistoryCompanion.insert(
              studySetId: studySetId,
              correctAnswers: 8,
              totalQuestions: 10,
            ),
          );

      final sessions = await (database.select(database.sessionHistory)
            ..where((t) => t.studySetId.equals(studySetId)))
          .get();

      expect(sessions.length, equals(2));
    });
  });
}
