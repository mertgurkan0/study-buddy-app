import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../data/repositories/study_set_repository.dart';
import '../../domain/models/study_set.dart';
import '../../domain/models/study_item.dart';

/// Provider for the StudySetRepository.
///
/// Uses the database from the app providers.
final studySetRepositoryProvider = Provider<StudySetRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return StudySetRepository(database);
});

/// Provider for the list of all study sets.
///
/// Returns an AsyncValue that can be in loading, error, or data state.
/// Automatically refreshes when invalidated.
final studySetListProvider =
    AsyncNotifierProvider<StudySetListNotifier, List<StudySet>>(
  StudySetListNotifier.new,
);

/// Notifier for managing the study set list.
class StudySetListNotifier extends AsyncNotifier<List<StudySet>> {
  @override
  Future<List<StudySet>> build() async {
    final repository = ref.watch(studySetRepositoryProvider);
    final result = await repository.getAll();
    return result.when(
      success: (data) => data,
      failure: (error) => throw Exception(error),
    );
  }

  /// Creates a new study set and refreshes the list.
  Future<void> create(String title) async {
    final repository = ref.read(studySetRepositoryProvider);
    final result = await repository.create(title);
    result.when(
      success: (_) => ref.invalidateSelf(),
      failure: (error) => throw Exception(error),
    );
  }

  /// Updates a study set and refreshes the list.
  Future<void> updateTitle(int id, String title) async {
    final repository = ref.read(studySetRepositoryProvider);
    final result = await repository.updateStudySet(id, title);
    result.when(
      success: (_) => ref.invalidateSelf(),
      failure: (error) => throw Exception(error),
    );
  }

  /// Deletes a study set and refreshes the list.
  Future<void> delete(int id) async {
    final repository = ref.read(studySetRepositoryProvider);
    final result = await repository.delete(id);
    result.when(
      success: (_) => ref.invalidateSelf(),
      failure: (error) => throw Exception(error),
    );
  }
}

/// Provider for a single study set by ID.
///
/// Returns an AsyncValue containing the study set details.
final studySetProvider =
    AsyncNotifierProvider.family<StudySetNotifier, StudySet, int>(
  StudySetNotifier.new,
);

/// Notifier for managing a single study set.
class StudySetNotifier extends FamilyAsyncNotifier<StudySet, int> {
  @override
  Future<StudySet> build(int arg) async {
    final repository = ref.watch(studySetRepositoryProvider);
    final result = await repository.getById(arg);
    return result.when(
      success: (data) => data,
      failure: (error) => throw Exception(error),
    );
  }

  /// Refreshes the study set data.
  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

/// Provider for items in a study set.
///
/// Returns an AsyncValue containing the list of study items.
final studyItemsProvider =
    AsyncNotifierProvider.family<StudyItemsNotifier, List<StudyItem>, int>(
  StudyItemsNotifier.new,
);

/// Notifier for managing study items in a study set.
class StudyItemsNotifier extends FamilyAsyncNotifier<List<StudyItem>, int> {
  @override
  Future<List<StudyItem>> build(int arg) async {
    final repository = ref.watch(studySetRepositoryProvider);
    final result = await repository.getItems(arg);
    return result.when(
      success: (data) => data,
      failure: (error) => throw Exception(error),
    );
  }

  /// Adds a new item to the study set.
  Future<void> add(String term, String definition) async {
    final repository = ref.read(studySetRepositoryProvider);
    final result = await repository.addItem(arg, term, definition);
    result.when(
      success: (_) {
        ref.invalidateSelf();
        // Also refresh the parent study set to update item count
        ref.invalidate(studySetProvider(arg));
        ref.invalidate(studySetListProvider);
      },
      failure: (error) => throw Exception(error),
    );
  }

  /// Updates an existing item.
  Future<void> updateItem(
    int itemId, {
    String? term,
    String? definition,
    bool? isFavorite,
  }) async {
    final repository = ref.read(studySetRepositoryProvider);
    final result = await repository.updateItem(
      itemId,
      term: term,
      definition: definition,
      isFavorite: isFavorite,
    );
    result.when(
      success: (_) => ref.invalidateSelf(),
      failure: (error) => throw Exception(error),
    );
  }

  /// Deletes an item from the study set.
  Future<void> deleteItem(int itemId) async {
    final repository = ref.read(studySetRepositoryProvider);
    final result = await repository.deleteItem(itemId);
    result.when(
      success: (_) {
        ref.invalidateSelf();
        // Also refresh the parent study set to update item count
        ref.invalidate(studySetProvider(arg));
        ref.invalidate(studySetListProvider);
      },
      failure: (error) => throw Exception(error),
    );
  }
}

/// Provider for all favorite items across all study sets.
final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<StudyItem>>(
  FavoritesNotifier.new,
);

/// Notifier for managing favorite items.
class FavoritesNotifier extends AsyncNotifier<List<StudyItem>> {
  @override
  Future<List<StudyItem>> build() async {
    final repository = ref.watch(studySetRepositoryProvider);
    final result = await repository.getFavorites();
    return result.when(
      success: (data) => data,
      failure: (error) => throw Exception(error),
    );
  }

  /// Toggles the favorite status of an item.
  Future<void> toggleFavorite(int itemId, bool isFavorite) async {
    final repository = ref.read(studySetRepositoryProvider);
    final result = await repository.updateItem(itemId, isFavorite: isFavorite);
    result.when(
      success: (_) => ref.invalidateSelf(),
      failure: (error) => throw Exception(error),
    );
  }
}

/// A favorite item enriched with its study set title.
class FavoriteItemWithSet {
  const FavoriteItemWithSet({
    required this.item,
    required this.studySetTitle,
  });

  final StudyItem item;
  final String studySetTitle;
}

/// Provider for favorites enriched with study set titles.
final favoritesWithSetsProvider =
    FutureProvider<List<FavoriteItemWithSet>>((ref) async {
  final favorites = await ref.watch(favoritesProvider.future);
  final repository = ref.watch(studySetRepositoryProvider);

  // Cache study set titles to avoid duplicate fetches
  final setTitles = <int, String>{};

  final result = <FavoriteItemWithSet>[];
  for (final item in favorites) {
    if (!setTitles.containsKey(item.studySetId)) {
      final setResult = await repository.getById(item.studySetId);
      setTitles[item.studySetId] = setResult.when(
        success: (s) => s.title,
        failure: (_) => 'Unknown Set',
      );
    }
    result.add(
      FavoriteItemWithSet(
        item: item,
        studySetTitle: setTitles[item.studySetId]!,
      ),
    );
  }
  return result;
});
