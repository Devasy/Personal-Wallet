import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart';
import '../utils/logger.dart';
import 'database_service.dart';

/// Utilities for database optimization implementation
/// Includes backup, verification, and migration helpers
class OptimizationUtils {
  final DatabaseService _dbService;

  OptimizationUtils(this._dbService);

  // ============================================
  // PHASE 1: BACKUP & PREPARATION
  // ============================================

  /// Backup current database to a timestamped file
  Future<String> backupDatabase() async {
    AppLogger.info('🔧 Starting database backup...');

    // Ensure database is initialized
    await _dbService.database;

    final dbPath = await getDatabasesPath();
    final sourceFile = File(join(dbPath, 'expense_tracker.db'));

    if (!await sourceFile.exists()) {
      throw Exception('Database file not found at: ${sourceFile.path}');
    }

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final backupFile = File(
      join(dbPath, 'expense_tracker_backup_$timestamp.db'),
    );

    await sourceFile.copy(backupFile.path);

    AppLogger.info('✅ Database backed up to: ${backupFile.path}');
    return backupFile.path;
  }

  /// Export net worth snapshots to JSON backup
  Future<String> exportNetWorthSnapshots() async {
    AppLogger.info('🔧 Exporting net worth snapshots...');

    final db = await _dbService.database;
    final snapshots = await db.query(
      'net_worth_snapshots',
      orderBy: 'date ASC',
    );

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final dbPath = await getDatabasesPath();
    final file = File(
      join(dbPath, 'net_worth_snapshots_backup_$timestamp.json'),
    );

    await file.writeAsString(jsonEncode(snapshots));

    AppLogger.info('✅ Exported ${snapshots.length} snapshots to: ${file.path}');
    return file.path;
  }

  /// Verify current account balances match calculated values
  Future<Map<String, dynamic>> verifyCurrentBalances() async {
    AppLogger.info('🔍 Verifying current balances...');

    final db = await _dbService.database;
    final accounts = await _dbService.getAccounts();

    int totalAccounts = 0;
    int validAccounts = 0;
    int invalidAccounts = 0;
    final List<Map<String, dynamic>> discrepancies = [];

    for (final account in accounts) {
      totalAccounts++;

      // Current stored balance
      final storedBalance = account.balance;

      // Calculated balance
      final result = await db.rawQuery(
        '''
        SELECT 
          SUM(CASE WHEN is_debit = 0 THEN converted_amount ELSE 0 END) as income,
          SUM(CASE WHEN is_debit = 1 THEN converted_amount ELSE 0 END) as expense
        FROM transactions 
        WHERE account_id = ?
      ''',
        [account.id],
      );

      final income = (result.first['income'] as num?)?.toDouble() ?? 0.0;
      final expense = (result.first['expense'] as num?)?.toDouble() ?? 0.0;
      final calculatedBalance = account.initialBalance + income - expense;

      final difference = (storedBalance - calculatedBalance).abs();

      if (difference > 0.01) {
        invalidAccounts++;
        AppLogger.warning(
          '⚠️ Account ${account.name}: Stored=$storedBalance, Calculated=$calculatedBalance, Diff=$difference',
        );
        discrepancies.add({
          'accountId': account.id,
          'accountName': account.name,
          'storedBalance': storedBalance,
          'calculatedBalance': calculatedBalance,
          'difference': difference,
        });
      } else {
        validAccounts++;
        AppLogger.debug('✅ Account ${account.name}: Balance verified');
      }
    }

    final summary = {
      'totalAccounts': totalAccounts,
      'validAccounts': validAccounts,
      'invalidAccounts': invalidAccounts,
      'discrepancies': discrepancies,
      'timestamp': DateTime.now().toIso8601String(),
    };

    if (invalidAccounts == 0) {
      AppLogger.info(
        '✅ All $totalAccounts account balances verified successfully',
      );
    } else {
      AppLogger.warning(
        '⚠️ Found $invalidAccounts accounts with balance discrepancies',
      );
    }

    return summary;
  }

  /// Run all Phase 1 preparation steps
  Future<Map<String, dynamic>> runPhase1Preparation() async {
    AppLogger.info('🚀 Starting Phase 1: Backup & Preparation');

    final results = <String, dynamic>{};

    try {
      // Step 1: Backup database
      results['databaseBackup'] = await backupDatabase();

      // Step 2: Export snapshots
      results['snapshotsBackup'] = await exportNetWorthSnapshots();

      // Step 3: Verify balances
      results['balanceVerification'] = await verifyCurrentBalances();

      results['success'] = true;
      results['timestamp'] = DateTime.now().toIso8601String();

      AppLogger.info('✅ Phase 1 preparation completed successfully');
    } catch (e, stackTrace) {
      AppLogger.error('❌ Phase 1 preparation failed: $e', stackTrace);
      results['success'] = false;
      results['error'] = e.toString();
    }

    return results;
  }

  // ============================================
  // VERIFICATION UTILITIES
  // ============================================

  /// Check for timestamp consistency issues
  Future<Map<String, dynamic>> verifyTimestampConsistency() async {
    AppLogger.info('🔍 Verifying timestamp consistency...');

    final db = await _dbService.database;

    // Check for future timestamps
    final futureCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            '''
        SELECT COUNT(*) FROM transactions 
        WHERE timestamp > ?
      ''',
            [DateTime.now().millisecondsSinceEpoch],
          ),
        ) ??
        0;

    if (futureCount > 0) {
      AppLogger.warning(
        '⚠️ Warning: $futureCount transactions have future timestamps',
      );
    }

    // Check for very old timestamps (potential errors)
    final epoch2000 = DateTime(2000).millisecondsSinceEpoch;
    final oldCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            '''
        SELECT COUNT(*) FROM transactions 
        WHERE timestamp < ?
      ''',
            [epoch2000],
          ),
        ) ??
        0;

    if (oldCount > 0) {
      AppLogger.warning('⚠️ Warning: $oldCount transactions before year 2000');
    }

    // Check for NULL timestamps
    final nullCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM transactions WHERE timestamp IS NULL',
          ),
        ) ??
        0;

    final result = {
      'futureTimestamps': futureCount,
      'oldTimestamps': oldCount,
      'nullTimestamps': nullCount,
      'hasIssues': futureCount > 0 || oldCount > 0 || nullCount > 0,
    };

    if (result['hasIssues'] == false) {
      AppLogger.info('✅ Timestamp verification complete - no issues found');
    }

    return result;
  }

  /// Get database statistics
  Future<Map<String, dynamic>> getDatabaseStats() async {
    final db = await _dbService.database;

    final transactionCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM transactions'),
        ) ??
        0;

    final accountCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM accounts WHERE is_active = 1',
          ),
        ) ??
        0;

    final snapshotCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM net_worth_snapshots'),
        ) ??
        0;

    final avgTransactionsPerAccount = accountCount > 0
        ? (transactionCount / accountCount).toStringAsFixed(1)
        : '0';

    final stats = {
      'transactions': transactionCount,
      'accounts': accountCount,
      'netWorthSnapshots': snapshotCount,
      'avgTransactionsPerAccount': avgTransactionsPerAccount,
    };

    AppLogger.info('📊 Database Statistics:');
    AppLogger.info('   Transactions: $transactionCount');
    AppLogger.info('   Accounts: $accountCount');
    AppLogger.info('   Net Worth Snapshots: $snapshotCount');
    AppLogger.info('   Avg transactions/account: $avgTransactionsPerAccount');

    return stats;
  }

  /// List all database backups
  Future<List<Map<String, dynamic>>> listBackups() async {
    final dbPath = await getDatabasesPath();
    final backupDir = Directory(dbPath);

    if (!await backupDir.exists()) {
      return [];
    }

    final backups = <Map<String, dynamic>>[];

    await for (final entity in backupDir.list()) {
      if (entity is File && entity.path.contains('expense_tracker_backup_')) {
        final fileName = basename(entity.path);
        final timestampStr = fileName
            .replaceAll('expense_tracker_backup_', '')
            .replaceAll('.db', '');

        try {
          final timestamp = int.parse(timestampStr);
          final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
          final size = await entity.length();

          backups.add({
            'path': entity.path,
            'fileName': fileName,
            'timestamp': timestamp,
            'date': date.toIso8601String(),
            'size': size,
            'sizeKB': (size / 1024).toStringAsFixed(2),
          });
        } catch (e) {
          AppLogger.warning('Skipping invalid backup file: $fileName');
        }
      }
    }

    // Sort by timestamp descending (newest first)
    backups.sort(
      (a, b) => (b['timestamp'] as int).compareTo(a['timestamp'] as int),
    );

    return backups;
  }

  /// Restore database from backup
  Future<void> restoreDatabaseFromBackup(String backupPath) async {
    AppLogger.info('🚨 Restoring database from backup...');
    AppLogger.info('   Source: $backupPath');

    final backupFile = File(backupPath);
    if (!await backupFile.exists()) {
      throw Exception('Backup file not found: $backupPath');
    }

    final dbPath = await getDatabasesPath();
    final currentFile = File(join(dbPath, 'expense_tracker.db'));

    // Close current database connection
    await _dbService.close();

    // Replace with backup
    await backupFile.copy(currentFile.path);

    AppLogger.info('✅ Database restored from backup');
    AppLogger.info('⚠️ Please restart the app to apply changes');
  }
}
