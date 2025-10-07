// Quick Database Test Script
// Run this to check if net_worth_snapshots table exists

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

Future<void> testDatabase() async {
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, 'expense_tracker.db');

  final db = await openDatabase(path);

  // Check database version
  final version = await db.getVersion();
  print('Database version: $version');

  // Check if table exists
  final tables = await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type='table' AND name='net_worth_snapshots'",
  );

  if (tables.isEmpty) {
    print('❌ net_worth_snapshots table does NOT exist');
    print('Available tables:');
    final allTables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table'",
    );
    for (final table in allTables) {
      print('  - ${table['name']}');
    }
  } else {
    print('✅ net_worth_snapshots table exists');

    // Check data
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM net_worth_snapshots'),
    );
    print('Snapshot count: $count');
  }

  await db.close();
}

void main() async {
  await testDatabase();
}
