import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/app/providers.dart';
import 'package:stubuddy/core/database/database.dart';

void main() {
  group('Providers', () {
    test('appInitializedProvider returns true', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final isInitialized = container.read(appInitializedProvider);
      expect(isInitialized, isTrue);
    });

    test('databaseProvider pattern with onDispose cleanup', () {
      // Verify the provider pattern is correctly configured.
      // We test with an in-memory database to avoid platform dependencies.
      // This verifies that:
      // 1. Provider returns an AppDatabase instance
      // 2. onDispose callback is triggered when container is disposed
      var disposeCallbackCalled = false;

      final testDatabaseProvider = Provider<AppDatabase>((ref) {
        final database = AppDatabase.forTesting(NativeDatabase.memory());
        ref.onDispose(() {
          database.close();
          disposeCallbackCalled = true;
        });
        return database;
      });

      final container = ProviderContainer();

      // Verify provider returns database instance
      final database = container.read(testDatabaseProvider);
      expect(database, isA<AppDatabase>());
      expect(database.schemaVersion, equals(1));

      // Verify dispose callback hasn't been called yet
      expect(disposeCallbackCalled, isFalse);

      // Dispose container - this should trigger onDispose
      container.dispose();

      // Verify dispose callback was called
      expect(disposeCallbackCalled, isTrue);
    });
  });
}
