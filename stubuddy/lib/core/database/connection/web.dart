import 'package:drift/drift.dart';
import 'package:drift/web.dart';

/// Creates a database connection for web platform.
///
/// Uses sql.js with IndexedDB persistence for web.
/// Requires sql.js to be loaded in index.html.
Future<QueryExecutor> createDatabaseConnection() async {
  return WebDatabase('stubuddy');
}
