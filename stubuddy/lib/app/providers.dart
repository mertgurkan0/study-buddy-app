import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/database/database.dart';
import 'router.dart';

/// Global application providers.
///
/// This file contains providers that are shared across the entire application.
/// Feature-specific providers should be placed in their respective feature folders.

/// Provides the main application database instance.
///
/// The database is a singleton that persists data locally using SQLite.
/// It is automatically closed when the provider is disposed.
final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => database.close());
  return database;
});

/// Provides the application router for navigation.
final routerProvider = Provider<GoRouter>((ref) {
  return goRouter;
});

/// Placeholder provider for testing Riverpod setup.
///
/// This can be removed once actual providers are added.
final appInitializedProvider = Provider<bool>((ref) {
  return true;
});
