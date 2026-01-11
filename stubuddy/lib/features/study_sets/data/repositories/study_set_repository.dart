import 'package:drift/drift.dart';

import '../../../../core/database/database.dart' as db;
import '../../../../core/utils/result.dart';
import '../../domain/models/study_set.dart';
import '../../domain/models/study_item.dart';

/// Repository for managing study set data.
///
/// Provides CRUD operations for study sets with Result-based error handling.
class StudySetRepository {
  StudySetRepository(this._db);

  final db.AppDatabase _db;

  /// Creates a new study set with the given title.
  ///
  /// Returns the created [StudySet] on success.
  Future<Result<StudySet>> create(String title) async {
    try {
      final now = DateTime.now();
      final id = await _db.into(_db.studySets).insert(
            db.StudySetsCompanion.insert(
              title: title,
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      return Result.success(
        StudySet(
          id: id,
          title: title,
          createdAt: now,
          updatedAt: now,
          itemCount: 0,
        ),
      );
    } catch (e) {
      return Result.failure('Failed to create study set: $e');
    }
  }

  /// Gets all study sets ordered by most recently updated.
  ///
  /// Returns a list of [StudySet] with item counts.
  Future<Result<List<StudySet>>> getAll() async {
    try {
      final query = _db.select(_db.studySets)
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
      final rows = await query.get();

      final studySets = <StudySet>[];
      for (final row in rows) {
        final itemCount = await _getItemCount(row.id);
        studySets.add(_mapToStudySet(row, itemCount));
      }

      return Result.success(studySets);
    } catch (e) {
      return Result.failure('Failed to get study sets: $e');
    }
  }

  /// Gets a study set by its ID.
  ///
  /// Returns the [StudySet] if found, or a failure if not found.
  Future<Result<StudySet>> getById(int id) async {
    try {
      final query = _db.select(_db.studySets)
        ..where((t) => t.id.equals(id));
      final row = await query.getSingleOrNull();

      if (row == null) {
        return const Result.failure('Study set not found');
      }

      final itemCount = await _getItemCount(id);
      return Result.success(_mapToStudySet(row, itemCount));
    } catch (e) {
      return Result.failure('Failed to get study set: $e');
    }
  }

  /// Updates a study set's title.
  ///
  /// Returns the updated [StudySet] on success.
  Future<Result<StudySet>> updateStudySet(int id, String title) async {
    try {
      final now = DateTime.now();
      final updated = await (_db.update(_db.studySets)
            ..where((t) => t.id.equals(id)))
          .write(
        db.StudySetsCompanion(
          title: Value(title),
          updatedAt: Value(now),
        ),
      );

      if (updated == 0) {
        return const Result.failure('Study set not found');
      }

      return getById(id);
    } catch (e) {
      return Result.failure('Failed to update study set: $e');
    }
  }

  /// Deletes a study set and all its items.
  ///
  /// Returns true on success.
  Future<Result<bool>> delete(int id) async {
    try {
      final deleted = await (_db.delete(_db.studySets)
            ..where((t) => t.id.equals(id)))
          .go();

      if (deleted == 0) {
        return const Result.failure('Study set not found');
      }

      return const Result.success(true);
    } catch (e) {
      return Result.failure('Failed to delete study set: $e');
    }
  }

  /// Gets all items in a study set.
  Future<Result<List<StudyItem>>> getItems(int studySetId) async {
    try {
      final query = _db.select(_db.studyItems)
        ..where((t) => t.studySetId.equals(studySetId));
      final rows = await query.get();

      return Result.success(rows.map(_mapToStudyItem).toList());
    } catch (e) {
      return Result.failure('Failed to get study items: $e');
    }
  }

  /// Adds a new item to a study set.
  Future<Result<StudyItem>> addItem(
    int studySetId,
    String term,
    String definition,
  ) async {
    try {
      final id = await _db.into(_db.studyItems).insert(
            db.StudyItemsCompanion.insert(
              studySetId: studySetId,
              term: term,
              definition: definition,
            ),
          );

      // Update the study set's updatedAt
      await (_db.update(_db.studySets)
            ..where((t) => t.id.equals(studySetId)))
          .write(
        db.StudySetsCompanion(
          updatedAt: Value(DateTime.now()),
        ),
      );

      return Result.success(
        StudyItem(
          id: id,
          studySetId: studySetId,
          term: term,
          definition: definition,
        ),
      );
    } catch (e) {
      return Result.failure('Failed to add study item: $e');
    }
  }

  /// Updates an existing study item.
  Future<Result<StudyItem>> updateItem(
    int itemId, {
    String? term,
    String? definition,
    bool? isFavorite,
    int? correctCount,
    int? incorrectCount,
  }) async {
    try {
      final companion = db.StudyItemsCompanion(
        term: term != null ? Value(term) : const Value.absent(),
        definition:
            definition != null ? Value(definition) : const Value.absent(),
        isFavorite:
            isFavorite != null ? Value(isFavorite) : const Value.absent(),
        correctCount:
            correctCount != null ? Value(correctCount) : const Value.absent(),
        incorrectCount: incorrectCount != null
            ? Value(incorrectCount)
            : const Value.absent(),
      );

      final updated = await (_db.update(_db.studyItems)
            ..where((t) => t.id.equals(itemId)))
          .write(companion);

      if (updated == 0) {
        return const Result.failure('Study item not found');
      }

      final query = _db.select(_db.studyItems)
        ..where((t) => t.id.equals(itemId));
      final row = await query.getSingle();

      // Update the study set's updatedAt
      await (_db.update(_db.studySets)
            ..where((t) => t.id.equals(row.studySetId)))
          .write(
        db.StudySetsCompanion(
          updatedAt: Value(DateTime.now()),
        ),
      );

      return Result.success(_mapToStudyItem(row));
    } catch (e) {
      return Result.failure('Failed to update study item: $e');
    }
  }

  /// Deletes a study item.
  Future<Result<bool>> deleteItem(int itemId) async {
    try {
      // Get the study set ID first to update its timestamp
      final query = _db.select(_db.studyItems)
        ..where((t) => t.id.equals(itemId));
      final item = await query.getSingleOrNull();

      if (item == null) {
        return const Result.failure('Study item not found');
      }

      await (_db.delete(_db.studyItems)..where((t) => t.id.equals(itemId)))
          .go();

      // Update the study set's updatedAt
      await (_db.update(_db.studySets)
            ..where((t) => t.id.equals(item.studySetId)))
          .write(
        db.StudySetsCompanion(
          updatedAt: Value(DateTime.now()),
        ),
      );

      return const Result.success(true);
    } catch (e) {
      return Result.failure('Failed to delete study item: $e');
    }
  }

  /// Gets all favorite items across all study sets.
  Future<Result<List<StudyItem>>> getFavorites() async {
    try {
      final query = _db.select(_db.studyItems)
        ..where((t) => t.isFavorite.equals(true));
      final rows = await query.get();

      return Result.success(rows.map(_mapToStudyItem).toList());
    } catch (e) {
      return Result.failure('Failed to get favorites: $e');
    }
  }

  Future<int> _getItemCount(int studySetId) async {
    final query = _db.select(_db.studyItems)
      ..where((t) => t.studySetId.equals(studySetId));
    final items = await query.get();
    return items.length;
  }

  StudySet _mapToStudySet(db.StudySet row, int itemCount) {
    return StudySet(
      id: row.id,
      title: row.title,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      itemCount: itemCount,
    );
  }

  StudyItem _mapToStudyItem(db.StudyItem row) {
    return StudyItem(
      id: row.id,
      studySetId: row.studySetId,
      term: row.term,
      definition: row.definition,
      isFavorite: row.isFavorite,
      correctCount: row.correctCount,
      incorrectCount: row.incorrectCount,
    );
  }
}
