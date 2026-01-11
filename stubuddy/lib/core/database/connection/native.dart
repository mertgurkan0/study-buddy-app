import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Creates a database connection for native platforms (iOS, Android, Windows, macOS, Linux).
///
/// The database file is stored in the app's documents directory
/// as 'stubuddy.sqlite'. Uses background isolate for better performance.
Future<QueryExecutor> createDatabaseConnection() async {
  final dbFolder = await getApplicationDocumentsDirectory();
  final file = File(p.join(dbFolder.path, 'stubuddy.sqlite'));
  return NativeDatabase.createInBackground(file);
}
