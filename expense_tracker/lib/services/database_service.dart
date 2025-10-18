import 'dart:async';
import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import '../models/currency.dart';
import '../models/budget.dart';
import '../models/gamification.dart';
import '../models/net_worth_snapshot.dart';
import '../models/category.dart';
import '../models/category_entity.dart';
import '../models/for_whom_entity.dart';
import '../utils/logger.dart';
import 'optimization_config.dart';

class DatabaseService {
  static const _databaseName = 'expense_tracker.db';
  static const _databaseVersion = 6;

  static Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create currencies table
    await db.execute('''
      CREATE TABLE currencies (
        code TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        symbol TEXT NOT NULL,
        exchange_rate REAL NOT NULL DEFAULT 1.0,
        is_primary INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create accounts table
    await db.execute('''
      CREATE TABLE accounts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0,
        initial_balance REAL NOT NULL DEFAULT 0,
        currency_code TEXT NOT NULL DEFAULT 'USD',
        color INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        is_debt INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (currency_code) REFERENCES currencies (code)
      )
    ''');

    // Create transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        account_id TEXT NOT NULL,
        description TEXT NOT NULL,
        amount REAL NOT NULL,
        original_currency TEXT NOT NULL,
        converted_amount REAL NOT NULL,
        category TEXT NOT NULL,
        for_whom TEXT,
        is_debit INTEGER NOT NULL,
        timestamp INTEGER NOT NULL,
        notes TEXT,
        receipt_path TEXT,
        income_source TEXT,
        FOREIGN KEY (account_id) REFERENCES accounts (id),
        FOREIGN KEY (original_currency) REFERENCES currencies (code)
      )
    ''');

    // Create categories table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        parent_category TEXT,
        icon_name TEXT,
        is_custom INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create indexes for better performance
    await db.execute(
      'CREATE INDEX idx_transactions_timestamp ON transactions (timestamp DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_account ON transactions (account_id)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_category ON transactions (category)',
    );

    // Create budgets table (v3)
    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        monthly_limit REAL NOT NULL,
        year INTEGER NOT NULL,
        month INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Create achievements table (v3)
    await db.execute('''
      CREATE TABLE achievements (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        points INTEGER NOT NULL,
        unlocked_at INTEGER NOT NULL,
        icon_name TEXT NOT NULL
      )
    ''');

    // Create user_points table (v3)
    await db.execute('''
      CREATE TABLE user_points (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        total_points INTEGER NOT NULL DEFAULT 0,
        level INTEGER NOT NULL DEFAULT 1,
        last_updated INTEGER NOT NULL
      )
    ''');

    // Create challenges table (v3)
    await db.execute('''
      CREATE TABLE challenges (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        target_value INTEGER NOT NULL,
        current_value INTEGER NOT NULL DEFAULT 0,
        reward_points INTEGER NOT NULL,
        start_date INTEGER NOT NULL,
        end_date INTEGER NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        type TEXT NOT NULL
      )
    ''');

    // Create net_worth_snapshots table (v4)
    await db.execute('''
      CREATE TABLE net_worth_snapshots (
        id TEXT PRIMARY KEY,
        total_balance REAL NOT NULL,
        date INTEGER NOT NULL,
        account_breakdown TEXT
      )
    ''');

    // Create index for net worth snapshots (v4)
    await db.execute(
      'CREATE INDEX idx_snapshots_date ON net_worth_snapshots (date DESC)',
    );

    // Initialize default user points
    await db.insert('user_points', {
      'id': const Uuid().v4(),
      'user_id': 'default_user',
      'total_points': 0,
      'level': 1,
      'last_updated': DateTime.now().millisecondsSinceEpoch,
    });

    // Insert default currencies
    for (final currency in SupportedCurrencies.all) {
      await db.insert('currencies', currency.toMap());
    }

    // Insert default account if none exists
    await _insertDefaultAccount(db);

    // Insert sample transactions for demo purposes only if database is empty
    await _insertSampleTransactionsIfEmpty(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add initial_balance column to accounts table
      await db.execute(
        'ALTER TABLE accounts ADD COLUMN initial_balance REAL NOT NULL DEFAULT 0',
      );

      // Set initial_balance to current balance for existing accounts
      await db.execute('UPDATE accounts SET initial_balance = balance');
    }

    if (oldVersion < 3) {
      // Create budgets table
      await db.execute('''
        CREATE TABLE budgets (
          id TEXT PRIMARY KEY,
          category TEXT NOT NULL,
          monthly_limit REAL NOT NULL,
          year INTEGER NOT NULL,
          month INTEGER NOT NULL,
          created_at INTEGER NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 1
        )
      ''');

      // Create achievements table
      await db.execute('''
        CREATE TABLE achievements (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          type TEXT NOT NULL,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          points INTEGER NOT NULL,
          unlocked_at INTEGER NOT NULL,
          icon_name TEXT NOT NULL
        )
      ''');

      // Create user_points table
      await db.execute('''
        CREATE TABLE user_points (
          id TEXT PRIMARY KEY,
          user_id TEXT NOT NULL,
          total_points INTEGER NOT NULL DEFAULT 0,
          level INTEGER NOT NULL DEFAULT 1,
          last_updated INTEGER NOT NULL
        )
      ''');

      // Create challenges table
      await db.execute('''
        CREATE TABLE challenges (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          target_value INTEGER NOT NULL,
          current_value INTEGER NOT NULL DEFAULT 0,
          reward_points INTEGER NOT NULL,
          start_date INTEGER NOT NULL,
          end_date INTEGER NOT NULL,
          is_completed INTEGER NOT NULL DEFAULT 0,
          type TEXT NOT NULL
        )
      ''');

      // Add income_source column to transactions table
      await db.execute(
        'ALTER TABLE transactions ADD COLUMN income_source TEXT',
      );

      // Initialize default user points
      await db.insert('user_points', {
        'id': const Uuid().v4(),
        'user_id': 'default_user',
        'total_points': 0,
        'level': 1,
        'last_updated': DateTime.now().millisecondsSinceEpoch,
      });
    }

    if (oldVersion < 4) {
      // Create net_worth_snapshots table
      await db.execute('''
        CREATE TABLE net_worth_snapshots (
          id TEXT PRIMARY KEY,
          total_balance REAL NOT NULL,
          date INTEGER NOT NULL,
          account_breakdown TEXT
        )
      ''');

      // Create index for faster date-based queries
      await db.execute(
        'CREATE INDEX idx_snapshots_date ON net_worth_snapshots (date DESC)',
      );
    }

    if (oldVersion < 5) {
      // Phase 2: Performance Optimization - Add indexes and balance tracking

      // Add last_balance_update column to accounts table for incremental balance updates
      await db.execute(
        'ALTER TABLE accounts ADD COLUMN last_balance_update INTEGER',
      );

      // Initialize last_balance_update to current timestamp for existing accounts
      await db.execute('UPDATE accounts SET last_balance_update = ?', [
        DateTime.now().millisecondsSinceEpoch,
      ]);

      // Create performance indexes
      await _addOptimizationIndexes(db);

      AppLogger.info(
        'Database upgraded to v5: Added optimization indexes and balance tracking',
      );
    }

    if (oldVersion < 6) {
      // Phase 6: Category & ForWhom Reference System
      AppLogger.info(
        'Starting database upgrade to v6: Category reference system',
      );

      try {
        // Step 1: Create new categories_v2 table
        await db.execute('''
          CREATE TABLE categories_v2 (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL UNIQUE,
            parent_category TEXT,
            icon_name TEXT NOT NULL DEFAULT 'category',
            color_value INTEGER,
            is_custom INTEGER NOT NULL DEFAULT 0,
            is_predefined INTEGER NOT NULL DEFAULT 1,
            is_active INTEGER NOT NULL DEFAULT 1,
            created_at INTEGER NOT NULL
          )
        ''');

        // Step 2: Create new for_whom_v2 table
        await db.execute('''
          CREATE TABLE for_whom_v2 (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL UNIQUE,
            color_value INTEGER,
            is_custom INTEGER NOT NULL DEFAULT 0,
            is_predefined INTEGER NOT NULL DEFAULT 1,
            is_active INTEGER NOT NULL DEFAULT 1,
            created_at INTEGER NOT NULL
          )
        ''');

        // Step 3: Create indexes for performance
        await db.execute(
          'CREATE INDEX idx_categories_v2_name ON categories_v2(name)',
        );
        await db.execute(
          'CREATE INDEX idx_for_whom_v2_name ON for_whom_v2(name)',
        );

        // Step 4: Seed predefined categories and for_whom options
        await _seedPredefinedCategoriesAndForWhom(db);

        // Step 5: Add new columns to transactions table
        await db.execute(
          'ALTER TABLE transactions ADD COLUMN category_id TEXT',
        );
        await db.execute(
          'ALTER TABLE transactions ADD COLUMN for_whom_id TEXT',
        );

        // Step 6: Migrate existing transaction data
        await _migrateTransactionCategoriesAndForWhom(db);

        // Step 7: Create indexes on new columns
        await db.execute(
          'CREATE INDEX idx_transactions_category_id ON transactions(category_id)',
        );
        await db.execute(
          'CREATE INDEX idx_transactions_for_whom_id ON transactions(for_whom_id)',
        );

        // Step 8: Verify migration
        final verificationResult = await _verifyV6Migration(db);
        if (!verificationResult) {
          throw Exception('Migration verification failed');
        }

        AppLogger.info(
          'Database successfully upgraded to v6: Category reference system active',
        );
      } catch (e) {
        AppLogger.error('Failed to upgrade to v6: $e');
        // Migration failed - data is still safe with old columns
        rethrow;
      }
    }
  }

  /// Add performance indexes for optimization (Phase 2)
  Future<void> _addOptimizationIndexes(Database db) async {
    // Index 1: Speed up transaction queries by account and date
    // Used by: _updateAccountBalance, getTransactionsByAccount, balance calculations
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_transactions_account_date 
      ON transactions (account_id, timestamp DESC)
    ''');

    // Index 2: Speed up net worth snapshot queries by date
    // Used by: getNetWorthHistory, daily snapshot generation
    // Note: idx_snapshots_date already exists from v4, this ensures proper naming
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_net_worth_snapshots_date 
      ON net_worth_snapshots (date DESC)
    ''');

    // Index 3: Speed up active account queries
    // Used by: getAllAccounts (active filter), net worth calculations
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_accounts_active 
      ON accounts (is_active)
    ''');

    AppLogger.info('Optimization indexes created successfully');
  }

  // ============================================================================
  // PHASE 3: INCREMENTAL BALANCE UPDATE METHODS
  // ============================================================================

  /// Incremental balance update - O(1) instead of O(n)
  /// Updates account balance by applying a delta instead of recalculating from scratch
  Future<void> _incrementalUpdateAccountBalance(
    String accountId,
    double delta,
    int timestamp,
  ) async {
    final db = await database;

    // Get current balance and last update time
    final accountResult = await db.query(
      'accounts',
      columns: ['balance', 'last_balance_update', 'name'],
      where: 'id = ?',
      whereArgs: [accountId],
    );

    if (accountResult.isEmpty) {
      AppLogger.warning('Account $accountId not found for incremental update');
      return;
    }

    final currentBalance =
        (accountResult.first['balance'] as num?)?.toDouble() ?? 0.0;
    final accountName = accountResult.first['name'] as String? ?? 'Unknown';
    final newBalance = currentBalance + delta;

    AppLogger.debug(
      '⚡ Incremental balance update for "$accountName": $currentBalance + $delta = $newBalance',
    );

    // Update balance and timestamp
    await db.update(
      'accounts',
      {'balance': newBalance, 'last_balance_update': timestamp},
      where: 'id = ?',
      whereArgs: [accountId],
    );

    // Phase 4: Update today's net worth snapshot incrementally
    if (OptimizationConfig.useIncrementalNetWorth) {
      final netWorthDelta = await _calculateNetWorthDelta(accountId, delta);
      await _updateTodayNetWorthSnapshot(netWorthDelta);
    }
  }

  /// Apply transaction delta to account balance
  /// Positive delta for income, negative delta for expenses
  Future<void> _applyTransactionDelta(Transaction transaction) async {
    final delta = transaction.isDebit
        ? -transaction
              .convertedAmount // Expense: subtract
        : transaction.convertedAmount; // Income: add

    await _incrementalUpdateAccountBalance(
      transaction.accountId,
      delta,
      transaction.timestamp.millisecondsSinceEpoch,
    );
  }

  /// Reverse transaction delta (used when deleting transactions)
  Future<void> _reverseTransactionDelta(Transaction transaction) async {
    final delta = transaction.isDebit
        ? transaction
              .convertedAmount // Reverse expense: add back
        : -transaction.convertedAmount; // Reverse income: subtract

    await _incrementalUpdateAccountBalance(
      transaction.accountId,
      delta,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Handle transaction update - calculate the difference between old and new
  Future<void> _handleTransactionUpdate(
    Transaction oldTransaction,
    Transaction newTransaction,
  ) async {
    // If account changed, need to update both accounts
    if (oldTransaction.accountId != newTransaction.accountId) {
      // Reverse the old transaction
      await _reverseTransactionDelta(oldTransaction);
      // Apply the new transaction
      await _applyTransactionDelta(newTransaction);
      return;
    }

    // Same account - calculate net delta
    final oldDelta = oldTransaction.isDebit
        ? -oldTransaction.convertedAmount
        : oldTransaction.convertedAmount;

    final newDelta = newTransaction.isDebit
        ? -newTransaction.convertedAmount
        : newTransaction.convertedAmount;

    final netDelta = newDelta - oldDelta;

    if (netDelta != 0) {
      await _incrementalUpdateAccountBalance(
        newTransaction.accountId,
        netDelta,
        newTransaction.timestamp.millisecondsSinceEpoch,
      );
    }
  }

  /// Verify incremental balance matches full recalculation (for debugging)
  Future<bool> _verifyIncrementalBalance(String accountId) async {
    final db = await database;

    // Get current balance (incremental)
    final accountResult = await db.query(
      'accounts',
      columns: ['balance', 'name'],
      where: 'id = ?',
      whereArgs: [accountId],
    );

    if (accountResult.isEmpty) return false;

    final incrementalBalance =
        (accountResult.first['balance'] as num?)?.toDouble() ?? 0.0;
    final accountName = accountResult.first['name'] as String? ?? 'Unknown';

    // Calculate balance from scratch (O(n) method)
    final initialBalanceResult = await db.query(
      'accounts',
      columns: ['initial_balance'],
      where: 'id = ?',
      whereArgs: [accountId],
    );

    final initialBalance =
        (initialBalanceResult.first['initial_balance'] as num?)?.toDouble() ??
        0.0;

    final transactionResult = await db.rawQuery(
      '''
      SELECT 
        SUM(CASE WHEN is_debit = 0 THEN converted_amount ELSE 0 END) as total_income,
        SUM(CASE WHEN is_debit = 1 THEN converted_amount ELSE 0 END) as total_expense
      FROM transactions 
      WHERE account_id = ?
    ''',
      [accountId],
    );

    final totalIncome =
        (transactionResult.first['total_income'] as num?)?.toDouble() ?? 0.0;
    final totalExpense =
        (transactionResult.first['total_expense'] as num?)?.toDouble() ?? 0.0;
    final calculatedBalance = initialBalance + totalIncome - totalExpense;

    final difference = (incrementalBalance - calculatedBalance).abs();
    final matches = difference < 0.01; // Allow for tiny floating point errors

    if (!matches) {
      AppLogger.warning(
        '⚠️ Balance mismatch for "$accountName": incremental=$incrementalBalance, calculated=$calculatedBalance',
      );
    } else {
      AppLogger.debug(
        '✅ Balance verified for "$accountName": $incrementalBalance',
      );
    }

    return matches;
  }

  // ============================================================================
  // PHASE 4: INCREMENTAL NET WORTH SNAPSHOT UPDATES
  // ============================================================================

  /// Update today's net worth snapshot incrementally when balance changes
  /// Called after balance updates to keep snapshot current
  Future<void> _updateTodayNetWorthSnapshot(double balanceDelta) async {
    if (!OptimizationConfig.useIncrementalNetWorth ||
        OptimizationConfig.isBulkOperation) {
      // Skip if optimization disabled or in bulk mode
      return;
    }

    final db = await database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    // Check if snapshot exists for today
    final existing = await db.query(
      'net_worth_snapshots',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
      ],
    );

    if (existing.isEmpty) {
      // No snapshot yet today - create one with full calculation
      await _createTodaySnapshot();
    } else {
      // Snapshot exists - update incrementally
      final currentBalance =
          (existing.first['total_balance'] as num?)?.toDouble() ?? 0.0;
      final newBalance = currentBalance + balanceDelta;

      await db.update(
        'net_worth_snapshots',
        {'total_balance': newBalance},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );

      AppLogger.debug(
        '⚡ Net worth snapshot updated: $currentBalance + $balanceDelta = $newBalance',
      );
    }
  }

  /// Create today's snapshot from scratch (full calculation)
  Future<void> _createTodaySnapshot() async {
    final db = await database;
    final accounts = await getAccounts();

    // Calculate total balance
    double totalBalance = 0.0;
    for (final account in accounts) {
      if (account.isDebt) {
        totalBalance -= account.balance;
      } else {
        totalBalance += account.balance;
      }
    }

    final today = DateTime.now();
    final snapshot = NetWorthSnapshot(
      id: const Uuid().v4(),
      totalBalance: totalBalance,
      date: today,
    );

    await db.insert('net_worth_snapshots', snapshot.toMap());
    AppLogger.debug('📊 Created net worth snapshot: $totalBalance');
  }

  /// Calculate net worth delta from transaction
  /// Considers account type (asset vs debt)
  Future<double> _calculateNetWorthDelta(
    String accountId,
    double balanceDelta,
  ) async {
    final db = await database;

    // Get account type
    final accountResult = await db.query(
      'accounts',
      columns: ['is_debt'],
      where: 'id = ?',
      whereArgs: [accountId],
    );

    if (accountResult.isEmpty) return 0.0;

    final isDebt = (accountResult.first['is_debt'] as int?) == 1;

    // For debt accounts, balance increase means net worth decrease
    // For asset accounts, balance increase means net worth increase
    return isDebt ? -balanceDelta : balanceDelta;
  }

  Future<void> _insertDefaultAccount(Database db) async {
    final defaultAccount = Account(
      id: 'default_account',
      name: 'Cash',
      type: AccountType.cash,
      balance: 0.0,
      currencyCode: 'USD',
      color: 0xFF4CAF50,
      createdAt: DateTime.now(),
    );

    await db.insert('accounts', defaultAccount.toMap());
  }

  Future<void> _insertSampleTransactionsIfEmpty(Database db) async {
    // Check if any transactions already exist
    final List<Map<String, dynamic>> existingTransactions = await db.query(
      'transactions',
      limit: 1,
    );

    // Only insert sample data if no transactions exist
    if (existingTransactions.isNotEmpty) {
      return;
    }

    final now = DateTime.now();
    final uuid = const Uuid();

    // Sample transactions for demonstration
    final sampleTransactions = [
      Transaction(
        id: uuid.v4(),
        accountId: 'default_account',
        description: 'Grocery Shopping',
        amount: 85.50,
        originalCurrency: 'USD',
        convertedAmount: 85.50,
        category: 'Food & Dining',
        isDebit: true,
        timestamp: now.subtract(const Duration(days: 1)),
        forWhom: 'Family',
      ),
      Transaction(
        id: uuid.v4(),
        accountId: 'default_account',
        description: 'Coffee',
        amount: 4.25,
        originalCurrency: 'USD',
        convertedAmount: 4.25,
        category: 'Food & Dining',
        isDebit: true,
        timestamp: now.subtract(const Duration(days: 2)),
        forWhom: 'Self',
      ),
      Transaction(
        id: uuid.v4(),
        accountId: 'default_account',
        description: 'Salary',
        amount: 3500.0,
        originalCurrency: 'USD',
        convertedAmount: 3500.0,
        category: 'Income',
        isDebit: false,
        timestamp: now.subtract(const Duration(days: 3)),
      ),
      Transaction(
        id: uuid.v4(),
        accountId: 'default_account',
        description: 'Gas Station',
        amount: 45.0,
        originalCurrency: 'USD',
        convertedAmount: 45.0,
        category: 'Transportation',
        isDebit: true,
        timestamp: now.subtract(const Duration(days: 4)),
        forWhom: 'Self',
      ),
      Transaction(
        id: uuid.v4(),
        accountId: 'default_account',
        description: 'Movie Tickets',
        amount: 24.0,
        originalCurrency: 'USD',
        convertedAmount: 24.0,
        category: 'Entertainment',
        isDebit: true,
        timestamp: now.subtract(const Duration(days: 5)),
        forWhom: 'Family',
      ),
    ];

    for (final transaction in sampleTransactions) {
      await db.insert('transactions', transaction.toMap());
    }
  }

  // Transaction operations
  Future<String> insertTransaction(Transaction transaction) async {
    final db = await database;

    AppLogger.debug('Inserting transaction:');
    AppLogger.debug('  Account ID: ${transaction.accountId}');
    AppLogger.debug('  Description: ${transaction.description}');
    AppLogger.debug('  Amount: ${transaction.convertedAmount}');
    AppLogger.debug('  Is Debit: ${transaction.isDebit}');

    await db.insert('transactions', transaction.toMap());

    // Phase 3: Use incremental update if enabled, otherwise fall back to full recalc
    if (OptimizationConfig.useIncrementalBalance &&
        !OptimizationConfig.isBulkOperation) {
      await _applyTransactionDelta(transaction);

      // Auto-verify if enabled
      if (OptimizationConfig.autoVerifyBalances) {
        await _verifyIncrementalBalance(transaction.accountId);
      }
    } else {
      // Fallback to full recalculation
      await _updateAccountBalance(transaction.accountId);
    }

    return transaction.id;
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final db = await database;

    // Phase 3: Get old transaction for incremental update
    Transaction? oldTransaction;
    if (OptimizationConfig.useIncrementalBalance &&
        !OptimizationConfig.isBulkOperation) {
      oldTransaction = await getTransaction(transaction.id);
    }

    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );

    // Phase 3: Use incremental update if enabled
    if (OptimizationConfig.useIncrementalBalance &&
        !OptimizationConfig.isBulkOperation &&
        oldTransaction != null) {
      await _handleTransactionUpdate(oldTransaction, transaction);

      // Auto-verify if enabled
      if (OptimizationConfig.autoVerifyBalances) {
        await _verifyIncrementalBalance(transaction.accountId);
        // Also verify old account if it changed
        if (oldTransaction.accountId != transaction.accountId) {
          await _verifyIncrementalBalance(oldTransaction.accountId);
        }
      }
    } else {
      // Fallback to full recalculation
      await _updateAccountBalance(transaction.accountId);
    }
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    final transaction = await getTransaction(id);

    if (transaction == null) return;

    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);

    // Phase 3: Use incremental update if enabled
    if (OptimizationConfig.useIncrementalBalance &&
        !OptimizationConfig.isBulkOperation) {
      await _reverseTransactionDelta(transaction);

      // Auto-verify if enabled
      if (OptimizationConfig.autoVerifyBalances) {
        await _verifyIncrementalBalance(transaction.accountId);
      }
    } else {
      // Fallback to full recalculation
      await _updateAccountBalance(transaction.accountId);
    }
  }

  // Add sample data for demo purposes
  Future<void> insertSampleData() async {
    final db = await database;
    await _insertSampleTransactionsIfEmpty(db);
  }

  // Remove demo/sample data if it exists to avoid mixing with imported data
  Future<void> clearSampleDataIfPresent() async {
    final db = await database;
    // check for the special default account used for demo
    final existing = await db.query(
      'accounts',
      where: 'id = ?',
      whereArgs: ['default_account'],
      limit: 1,
    );
    if (existing.isEmpty) return;

    // delete its transactions first
    await db.delete(
      'transactions',
      where: 'account_id = ?',
      whereArgs: ['default_account'],
    );
    // then delete the account
    await db.delete(
      'accounts',
      where: 'id = ?',
      whereArgs: ['default_account'],
    );

    // Recompute balances for all remaining accounts
    final accounts = await db.query('accounts');
    for (final a in accounts) {
      final id = a['id'] as String;
      await _updateAccountBalance(id);
    }
  }

  Future<Transaction?> getTransaction(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Transaction.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Transaction>> getTransactions({
    int? limit,
    int? offset,
    String? accountId,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;

    String where = '';
    List<dynamic> whereArgs = [];

    if (accountId != null) {
      where += 'account_id = ?';
      whereArgs.add(accountId);
    }

    if (category != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'category = ?';
      whereArgs.add(category);
    }

    if (startDate != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'timestamp >= ?';
      whereArgs.add(startDate.millisecondsSinceEpoch);
    }

    if (endDate != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'timestamp <= ?';
      whereArgs.add(endDate.millisecondsSinceEpoch);
    }

    final List<Map<String, dynamic>> maps = await db.query(
      'transactions',
      where: where.isEmpty ? null : where,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'timestamp DESC',
      limit: limit,
      offset: offset,
    );

    return List.generate(maps.length, (i) {
      return Transaction.fromMap(maps[i]);
    });
  }

  // Account operations
  Future<String> insertAccount(Account account) async {
    final db = await database;
    await db.insert('accounts', account.toMap());
    return account.id;
  }

  Future<void> updateAccount(Account account) async {
    final db = await database;
    await db.update(
      'accounts',
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  Future<void> deleteAccount(String id) async {
    final db = await database;
    await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }

  Future<Account?> getAccount(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'accounts',
      where: 'id = ? AND is_active = 1',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return Account.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Account>> getAccounts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'accounts',
      where: 'is_active = 1',
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) {
      return Account.fromMap(maps[i]);
    });
  }

  Future<Account?> getDefaultAccount() async {
    final accounts = await getAccounts();
    return accounts.isNotEmpty ? accounts.first : null;
  }

  Future<void> _updateAccountBalance(String accountId) async {
    final db = await database;

    // Get the account's initial balance
    final accountResult = await db.query(
      'accounts',
      columns: ['initial_balance', 'name'],
      where: 'id = ?',
      whereArgs: [accountId],
    );

    double initialBalance = 0.0;
    String accountName = 'Unknown';
    if (accountResult.isNotEmpty) {
      initialBalance =
          (accountResult.first['initial_balance'] as num?)?.toDouble() ?? 0.0;
      accountName = accountResult.first['name'] as String? ?? 'Unknown';
    }

    // Calculate total from transactions
    final result = await db.rawQuery(
      '''
      SELECT 
        SUM(CASE WHEN is_debit = 0 THEN converted_amount ELSE 0 END) as total_income,
        SUM(CASE WHEN is_debit = 1 THEN converted_amount ELSE 0 END) as total_expense
      FROM transactions 
      WHERE account_id = ?
    ''',
      [accountId],
    );

    final totalIncome =
        (result.first['total_income'] as num?)?.toDouble() ?? 0.0;
    final totalExpense =
        (result.first['total_expense'] as num?)?.toDouble() ?? 0.0;

    // Balance = initial balance + income - expenses
    final balance = initialBalance + totalIncome - totalExpense;

    AppLogger.debug('Updating balance for account $accountName ($accountId)');
    AppLogger.debug('  Initial balance: $initialBalance');
    AppLogger.debug('  Total income: $totalIncome');
    AppLogger.debug('  Total expense: $totalExpense');
    AppLogger.debug('  New balance: $balance');

    await db.update(
      'accounts',
      {'balance': balance},
      where: 'id = ?',
      whereArgs: [accountId],
    );
  }

  // Set account balance directly (for CSV imports with explicit balance data)
  Future<void> setAccountBalance(String accountId, double balance) async {
    final db = await database;
    await db.update(
      'accounts',
      {'balance': balance, 'initial_balance': balance},
      where: 'id = ?',
      whereArgs: [accountId],
    );
  }

  // Set account balance by name
  Future<void> setAccountBalanceByName(
    String accountName,
    double balance,
  ) async {
    final db = await database;

    AppLogger.debug('Setting balance for account "$accountName" to $balance');

    // Get the first account with this name (in case there are duplicates)
    final accounts = await db.query(
      'accounts',
      where: 'LOWER(TRIM(name)) = ?',
      whereArgs: [accountName.toLowerCase().trim()],
      limit: 1,
    );

    if (accounts.isNotEmpty) {
      final accountId = accounts.first['id'] as String;
      await db.update(
        'accounts',
        {'balance': balance, 'initial_balance': balance},
        where: 'id = ?',
        whereArgs: [accountId],
      );
      AppLogger.debug('Updated account $accountId with name "$accountName"');
    } else {
      AppLogger.warning('No account found with name "$accountName"');
    }
  }

  // Set account balance from CSV - calculates proper initial balance
  Future<void> setAccountBalanceFromCSV(
    String accountName,
    double csvBalance,
  ) async {
    final db = await database;

    AppLogger.debug(
      'DEBUG: Setting balance from CSV for account "$accountName" to $csvBalance',
    );

    // Get the first account with this name (in case there are duplicates)
    final accounts = await db.query(
      'accounts',
      where: 'LOWER(TRIM(name)) = ?',
      whereArgs: [accountName.toLowerCase().trim()],
      limit: 1,
    );

    if (accounts.isNotEmpty) {
      final accountId = accounts.first['id'] as String;

      // Calculate current balance from transactions (starting from 0)
      final result = await db.rawQuery(
        '''
        SELECT 
          SUM(CASE WHEN is_debit = 0 THEN converted_amount ELSE 0 END) as total_income,
          SUM(CASE WHEN is_debit = 1 THEN converted_amount ELSE 0 END) as total_expense
        FROM transactions 
        WHERE account_id = ?
      ''',
        [accountId],
      );

      final totalIncome =
          (result.first['total_income'] as num?)?.toDouble() ?? 0.0;
      final totalExpense =
          (result.first['total_expense'] as num?)?.toDouble() ?? 0.0;
      final computedBalance = totalIncome - totalExpense;

      // The initial balance is the difference between CSV balance and computed balance
      final initialBalance = csvBalance - computedBalance;

      AppLogger.debug(
        'DEBUG: CSV balance: $csvBalance, Computed from transactions: $computedBalance',
      );
      AppLogger.debug('Calculated initial balance: $initialBalance');
      AppLogger.debug(
        'DEBUG: Verification: $initialBalance + $totalIncome - $totalExpense = ${initialBalance + totalIncome - totalExpense} (should equal $csvBalance)',
      );

      await db.update(
        'accounts',
        {'balance': csvBalance, 'initial_balance': initialBalance},
        where: 'id = ?',
        whereArgs: [accountId],
      );
      AppLogger.debug(
        'DEBUG: Updated account $accountId with CSV balance $csvBalance and initial balance $initialBalance',
      );
    } else {
      AppLogger.warning('No account found with name "$accountName"');
    }
  }

  // Method to clean up the database - removes duplicates and fixes balances
  Future<void> cleanupDatabase() async {
    AppLogger.debug('Starting database cleanup...');

    // 1. Remove duplicate accounts
    await removeDuplicateAccounts();

    // 2. Recalculate all account balances
    final accounts = await getAccounts();
    for (final account in accounts) {
      await _updateAccountBalance(account.id);
    }

    AppLogger.debug('Database cleanup completed');
  }

  // Clean up duplicate accounts (keep the first one found)
  Future<void> removeDuplicateAccounts() async {
    final db = await database;

    // Get all accounts grouped by name (case-insensitive)
    final accounts = await getAccounts();
    final accountsByName = <String, List<Account>>{};

    for (final account in accounts) {
      final normalizedName = account.name.toLowerCase().trim();
      accountsByName.putIfAbsent(normalizedName, () => []).add(account);
    }

    // Remove duplicates (keep the first one)
    for (final entry in accountsByName.entries) {
      if (entry.value.length > 1) {
        AppLogger.debug(
          'DEBUG: Found ${entry.value.length} accounts with name "${entry.key}"',
        );

        // Keep the first account, delete the rest
        for (int i = 1; i < entry.value.length; i++) {
          final duplicateAccount = entry.value[i];
          AppLogger.debug(
            'DEBUG: Removing duplicate account ${duplicateAccount.id} (${duplicateAccount.name})',
          );

          // Move transactions from duplicate to the main account
          await db.update(
            'transactions',
            {'account_id': entry.value[0].id},
            where: 'account_id = ?',
            whereArgs: [duplicateAccount.id],
          );

          // Delete the duplicate account
          await db.delete(
            'accounts',
            where: 'id = ?',
            whereArgs: [duplicateAccount.id],
          );
        }

        // Recalculate balance for the remaining account
        await _updateAccountBalance(entry.value[0].id);
      }
    }
  }

  // Net worth calculation
  Future<double> getNetWorth() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT 
        SUM(CASE WHEN is_debt = 0 THEN balance ELSE -balance END) as net_worth
      FROM accounts 
      WHERE is_active = 1
    ''');

    return (result.first['net_worth'] as num?)?.toDouble() ?? 0.0;
  }

  // Monthly data for charts
  Future<Map<String, double>> getMonthlyData(DateTime month) async {
    final db = await database;

    final startOfMonth = DateTime(month.year, month.month, 1);
    final endOfMonth = DateTime(
      month.year,
      month.month + 1,
      1,
    ).subtract(const Duration(milliseconds: 1));

    final result = await db.rawQuery(
      '''
      SELECT 
        SUM(CASE WHEN is_debit = 0 THEN converted_amount ELSE 0 END) as total_income,
        SUM(CASE WHEN is_debit = 1 THEN converted_amount ELSE 0 END) as total_expense
      FROM transactions 
      WHERE timestamp >= ? AND timestamp <= ?
    ''',
      [startOfMonth.millisecondsSinceEpoch, endOfMonth.millisecondsSinceEpoch],
    );

    final totalIncome =
        (result.first['total_income'] as num?)?.toDouble() ?? 0.0;
    final totalExpense =
        (result.first['total_expense'] as num?)?.toDouble() ?? 0.0;

    return {'income': totalIncome, 'expense': totalExpense};
  }

  // Close database
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  // ==================== Budget Operations ====================

  Future<List<Budget>> getBudgets() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('budgets');
    return List.generate(maps.length, (i) => Budget.fromMap(maps[i]));
  }

  Future<String> insertBudget(Budget budget) async {
    final db = await database;
    await db.insert('budgets', budget.toMap());
    return budget.id;
  }

  Future<void> updateBudget(Budget budget) async {
    final db = await database;
    await db.update(
      'budgets',
      budget.toMap(),
      where: 'id = ?',
      whereArgs: [budget.id],
    );
  }

  Future<void> deleteBudget(String id) async {
    final db = await database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getCategorySpending(
    String category,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT SUM(converted_amount) as total
      FROM transactions
      WHERE category = ? 
        AND is_debit = 1
        AND timestamp >= ?
        AND timestamp <= ?
    ''',
      [
        category,
        startDate.millisecondsSinceEpoch,
        endDate.millisecondsSinceEpoch,
      ],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getAverageCategorySpending(
    String category,
    DateTime startDate,
    DateTime endDate,
  ) async {
    final db = await database;

    // Calculate number of months in the period
    final monthsDiff =
        (endDate.year - startDate.year) * 12 +
        (endDate.month - startDate.month);

    if (monthsDiff <= 0) return 0.0;

    final result = await db.rawQuery(
      '''
      SELECT SUM(converted_amount) as total
      FROM transactions
      WHERE category = ? 
        AND is_debit = 1
        AND timestamp >= ?
        AND timestamp <= ?
    ''',
      [
        category,
        startDate.millisecondsSinceEpoch,
        endDate.millisecondsSinceEpoch,
      ],
    );

    final total = (result.first['total'] as num?)?.toDouble() ?? 0.0;
    return total / monthsDiff;
  }

  // ==================== Gamification Operations ====================

  Future<UserPoints?> getUserPoints(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'user_points',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (maps.isEmpty) return null;
    return UserPoints.fromMap(maps.first);
  }

  Future<void> updateUserPoints(UserPoints points) async {
    final db = await database;
    await db.update(
      'user_points',
      points.toMap(),
      where: 'user_id = ?',
      whereArgs: [points.userId],
    );
  }

  Future<void> addPoints(String userId, int points) async {
    final userPoints = await getUserPoints(userId);
    if (userPoints == null) return;

    final newTotalPoints = userPoints.totalPoints + points;
    final newLevel = (newTotalPoints / 100).floor() + 1;

    await updateUserPoints(
      userPoints.copyWith(
        totalPoints: newTotalPoints,
        level: newLevel,
        lastUpdated: DateTime.now(),
      ),
    );
  }

  Future<List<Achievement>> getAchievements(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'achievements',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'unlocked_at DESC',
    );

    return List.generate(maps.length, (i) => Achievement.fromMap(maps[i]));
  }

  Future<void> unlockAchievement(Achievement achievement) async {
    final db = await database;
    await db.insert('achievements', achievement.toMap());
    await addPoints(achievement.userId, achievement.points);
  }

  Future<List<Challenge>> getChallenges() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'challenges',
      orderBy: 'end_date DESC',
    );

    return List.generate(maps.length, (i) => Challenge.fromMap(maps[i]));
  }

  Future<void> insertChallenge(Challenge challenge) async {
    final db = await database;
    await db.insert('challenges', challenge.toMap());
  }

  Future<void> updateChallenge(Challenge challenge) async {
    final db = await database;
    await db.update(
      'challenges',
      challenge.toMap(),
      where: 'id = ?',
      whereArgs: [challenge.id],
    );
  }

  Future<void> completeChallenge(Challenge challenge, String userId) async {
    await updateChallenge(
      challenge.copyWith(
        isCompleted: true,
        currentValue: challenge.targetValue,
      ),
    );
    await addPoints(userId, challenge.rewardPoints);
  }

  // ==================== Income Source Analysis ====================

  Future<Map<String, double>> getIncomeBySource({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;

    String query = '''
      SELECT income_source, SUM(converted_amount) as total
      FROM transactions
      WHERE is_debit = 0
    ''';

    List<dynamic> args = [];

    if (startDate != null) {
      query += ' AND timestamp >= ?';
      args.add(startDate.millisecondsSinceEpoch);
    }

    if (endDate != null) {
      query += ' AND timestamp <= ?';
      args.add(endDate.millisecondsSinceEpoch);
    }

    query += ' GROUP BY income_source';

    final result = await db.rawQuery(query, args);

    final Map<String, double> incomeBySource = {};
    for (final row in result) {
      final source = row['income_source'] as String? ?? 'salary';
      final total = (row['total'] as num?)?.toDouble() ?? 0.0;
      incomeBySource[source] = total;
    }

    return incomeBySource;
  }

  Future<int> checkNoSpendDay(DateTime date) async {
    final db = await database;

    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) as count
      FROM transactions
      WHERE is_debit = 1
        AND timestamp >= ?
        AND timestamp <= ?
    ''',
      [startOfDay.millisecondsSinceEpoch, endOfDay.millisecondsSinceEpoch],
    );

    return (result.first['count'] as int?) ?? 0;
  }

  // ==================== Net Worth Tracking ====================

  /// Records a daily snapshot of total net worth
  Future<void> recordNetWorthSnapshot() async {
    final db = await database;
    final accounts = await getAccounts();

    // Calculate total balance across all accounts
    double totalBalance = 0.0;
    for (final account in accounts) {
      if (account.isDebt) {
        totalBalance -= account.balance;
      } else {
        totalBalance += account.balance;
      }
    }

    // Check if a snapshot already exists for today
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    final existing = await db.query(
      'net_worth_snapshots',
      where: 'date >= ? AND date <= ?',
      whereArgs: [
        startOfDay.millisecondsSinceEpoch,
        endOfDay.millisecondsSinceEpoch,
      ],
    );

    if (existing.isEmpty) {
      // Create new snapshot
      final snapshot = NetWorthSnapshot(
        id: const Uuid().v4(),
        totalBalance: totalBalance,
        date: today,
      );

      await db.insert('net_worth_snapshots', snapshot.toMap());
    } else {
      // Update existing snapshot
      await db.update(
        'net_worth_snapshots',
        {'total_balance': totalBalance},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  /// Gets net worth snapshots within a date range
  Future<List<NetWorthSnapshot>> getNetWorthSnapshots({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;

    String query = 'SELECT * FROM net_worth_snapshots';
    List<dynamic> args = [];

    if (startDate != null || endDate != null) {
      query += ' WHERE';
      if (startDate != null) {
        query += ' date >= ?';
        args.add(startDate.millisecondsSinceEpoch);
        print(
          '🔍 Filtering snapshots from: $startDate (${startDate.millisecondsSinceEpoch})',
        );
      }
      if (endDate != null) {
        if (startDate != null) query += ' AND';
        query += ' date <= ?';
        args.add(endDate.millisecondsSinceEpoch);
        print(
          '🔍 Filtering snapshots to: $endDate (${endDate.millisecondsSinceEpoch})',
        );
      }
    }

    query += ' ORDER BY date ASC';

    print('📊 Query: $query');
    print('📊 Args: $args');
    final result = await db.rawQuery(query, args);
    print('📊 Raw result count: ${result.length}');
    if (result.isNotEmpty) {
      print('📊 First snapshot: ${result.first}');
      print('📊 Last snapshot: ${result.last}');
    }
    final snapshots = result
        .map((map) => NetWorthSnapshot.fromMap(map))
        .toList();
    print('📊 Returning ${snapshots.length} snapshots');
    return snapshots;
  }

  /// Gets the all-time high net worth and its date
  Future<NetWorthSnapshot?> getAllTimeHighNetWorth() async {
    final db = await database;

    final result = await db.query(
      'net_worth_snapshots',
      orderBy: 'total_balance DESC',
      limit: 1,
    );

    if (result.isEmpty) return null;
    return NetWorthSnapshot.fromMap(result.first);
  }

  /// Calculates net worth statistics for the given period
  Future<NetWorthStatistics> getNetWorthStatistics() async {
    final now = DateTime.now();
    final accounts = await getAccounts();

    // Calculate current net worth
    double currentNetWorth = 0.0;
    for (final account in accounts) {
      if (account.isDebt) {
        currentNetWorth -= account.balance;
      } else {
        currentNetWorth += account.balance;
      }
    }

    // Get all-time high
    final allTimeHighSnapshot = await getAllTimeHighNetWorth();
    final allTimeHigh = allTimeHighSnapshot?.totalBalance ?? currentNetWorth;
    final allTimeHighDate = allTimeHighSnapshot?.date ?? now;

    // Growth this month
    final startOfMonth = DateTime(now.year, now.month, 1);
    final monthSnapshots = await getNetWorthSnapshots(
      startDate: startOfMonth,
      endDate: now,
    );

    double growthThisMonth = 0.0;
    double growthPercentageThisMonth = 0.0;

    if (monthSnapshots.isNotEmpty) {
      final startMonthBalance = monthSnapshots.first.totalBalance;
      growthThisMonth = currentNetWorth - startMonthBalance;
      if (startMonthBalance > 0) {
        growthPercentageThisMonth = (growthThisMonth / startMonthBalance) * 100;
      }
    }

    // Average monthly growth (last 6 months)
    final sixMonthsAgo = DateTime(now.year, now.month - 6, 1);
    final sixMonthSnapshots = await getNetWorthSnapshots(
      startDate: sixMonthsAgo,
      endDate: now,
    );

    double averageMonthlyGrowth = 0.0;
    if (sixMonthSnapshots.length >= 2) {
      final startBalance = sixMonthSnapshots.first.totalBalance;
      final totalGrowth = currentNetWorth - startBalance;
      final monthsElapsed =
          (now.difference(sixMonthSnapshots.first.date).inDays / 30).ceil();
      if (monthsElapsed > 0) {
        averageMonthlyGrowth = totalGrowth / monthsElapsed;
      }
    }

    // Growth this year
    final startOfYear = DateTime(now.year, 1, 1);
    final yearSnapshots = await getNetWorthSnapshots(
      startDate: startOfYear,
      endDate: now,
    );

    double growthThisYear = 0.0;
    double growthPercentageThisYear = 0.0;

    if (yearSnapshots.isNotEmpty) {
      final startYearBalance = yearSnapshots.first.totalBalance;
      growthThisYear = currentNetWorth - startYearBalance;
      if (startYearBalance > 0) {
        growthPercentageThisYear = (growthThisYear / startYearBalance) * 100;
      }
    }

    return NetWorthStatistics(
      currentNetWorth: currentNetWorth,
      allTimeHigh: allTimeHigh,
      allTimeHighDate: allTimeHighDate,
      growthThisMonth: growthThisMonth,
      growthPercentageThisMonth: growthPercentageThisMonth,
      averageMonthlyGrowth: averageMonthlyGrowth,
      growthThisYear: growthThisYear,
      growthPercentageThisYear: growthPercentageThisYear,
    );
  }

  /// Generates historical snapshots from existing transaction data (one-time migration)
  Future<void> generateHistoricalSnapshots() async {
    print('🚀🚀🚀 GENERATE HISTORICAL SNAPSHOTS CALLED 🚀🚀🚀');
    final db = await database;

    print('🔍 Checking for existing snapshots...');
    // Check if snapshots already exist
    final existingCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM net_worth_snapshots'),
    );

    print('📊 Existing snapshot count: $existingCount');
    if (existingCount != null && existingCount > 0) {
      print('✅ Snapshots already exist, skipping generation');
      print('   (To regenerate, delete net_worth_snapshots table data first)');
      return; // Already have snapshots
    }

    print('🔄 Generating historical snapshots...');
    // Get the date of the first transaction
    final firstTransactionResult = await db.query(
      'transactions',
      orderBy: 'timestamp ASC',
      limit: 1,
    );

    if (firstTransactionResult.isEmpty) {
      print('⚠️ No transactions found, cannot generate snapshots');
      return;
    }

    final firstDate = DateTime.fromMillisecondsSinceEpoch(
      firstTransactionResult.first['timestamp'] as int,
    );
    print('📅 First transaction date: $firstDate');

    // Get all accounts with their initial balances
    final accounts = await getAccounts();
    print('💰 Found ${accounts.length} accounts');

    // Generate snapshots for each day from first transaction to today
    DateTime currentDate = DateTime(
      firstDate.year,
      firstDate.month,
      firstDate.day,
    );
    final today = DateTime.now();
    final endDate = DateTime(today.year, today.month, today.day);

    print('🗓️ Generating snapshots from $currentDate to $endDate');
    int snapshotCount = 0;

    while (currentDate.isBefore(endDate) ||
        currentDate.isAtSameMomentAs(endDate)) {
      // Calculate balance for this date
      double totalBalance = 0.0;

      for (final account in accounts) {
        // Start with initial balance
        double accountBalance = account.initialBalance;

        // Add all transactions up to this date
        final transactions = await db.query(
          'transactions',
          where: 'account_id = ? AND timestamp <= ?',
          whereArgs: [
            account.id,
            currentDate
                .add(const Duration(hours: 23, minutes: 59))
                .millisecondsSinceEpoch,
          ],
        );

        for (final txnMap in transactions) {
          final isDebit = (txnMap['is_debit'] as int) == 1;
          final amount = (txnMap['converted_amount'] as num).toDouble();

          if (isDebit) {
            accountBalance -= amount;
          } else {
            accountBalance += amount;
          }
        }

        if (account.isDebt) {
          totalBalance -= accountBalance;
        } else {
          totalBalance += accountBalance;
        }
      }

      // Insert snapshot
      final snapshot = NetWorthSnapshot(
        id: const Uuid().v4(),
        totalBalance: totalBalance,
        date: currentDate,
      );

      await db.insert('net_worth_snapshots', snapshot.toMap());
      snapshotCount++;

      // Move to next day
      currentDate = currentDate.add(const Duration(days: 1));
    }

    print('✅ Generated $snapshotCount historical snapshots');
  }

  /// Force upgrade database to version 4 (for existing installations)
  /// Call this once to upgrade without losing data
  Future<void> forceUpgradeToV4() async {
    print('🔧🔧🔧 FORCE UPGRADE TO V4 CALLED 🔧🔧🔧');
    final db = await database;
    final currentVersion = await db.getVersion();

    print('Current database version: $currentVersion');

    if (currentVersion < 4) {
      print('Upgrading database from v$currentVersion to v4...');
      await _onUpgrade(db, currentVersion, 4);
      await db.setVersion(4);
      print('✅ Database upgraded to version 4');
    } else {
      print('Database is already at version $currentVersion');
    }
  }

  /// Debug method to check database state
  Future<void> debugDatabaseState() async {
    final db = await database;

    // Count transactions
    final txnCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM transactions'),
    );
    print('📊 Total transactions: $txnCount');

    // Count accounts
    final accCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM accounts'),
    );
    print('📊 Total accounts: $accCount');

    // Count snapshots
    final snapCount = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM net_worth_snapshots'),
    );
    print('📊 Total snapshots: $snapCount');

    // Show sample snapshot if exists
    if (snapCount != null && snapCount > 0) {
      final sample = await db.query('net_worth_snapshots', limit: 1);
      print('📊 Sample snapshot: $sample');
    }
  }

  /// Clear all net worth snapshots (useful for regeneration after bug fixes)
  Future<void> clearNetWorthSnapshots() async {
    final db = await database;
    await db.delete('net_worth_snapshots');
    print('🗑️ All net worth snapshots cleared');
  }

  // ==================== CUSTOM CATEGORIES METHODS ====================

  /// Seed predefined categories and for_whom options (v6 migration)
  Future<void> _seedPredefinedCategoriesAndForWhom(Database db) async {
    final uuid = const Uuid();
    final now = DateTime.now().millisecondsSinceEpoch;

    // Seed predefined categories from PredefinedCategories
    final predefinedCategories = PredefinedCategories.all;

    for (final entry in predefinedCategories.entries) {
      for (final category in entry.value) {
        try {
          await db.insert('categories_v2', {
            'id': uuid.v4(),
            'name': category.name,
            'parent_category': category.parentCategory,
            'icon_name': category.iconName,
            'color_value': null, // No default colors for predefined
            'is_custom': 0,
            'is_predefined': 1,
            'is_active': 1,
            'created_at': now,
          });
        } catch (e) {
          // Skip if already exists (might happen in retry scenarios)
          AppLogger.debug('Category ${category.name} already exists, skipping');
        }
      }
    }

    // Seed predefined for_whom options
    final predefinedForWhom = [
      'Self',
      'Family',
      'Friends',
      'Office Colleagues',
      'Parents',
      'Siblings',
      'Business',
    ];

    for (final option in predefinedForWhom) {
      try {
        await db.insert('for_whom_v2', {
          'id': uuid.v4(),
          'name': option,
          'color_value': null,
          'is_custom': 0,
          'is_predefined': 1,
          'is_active': 1,
          'created_at': now,
        });
      } catch (e) {
        AppLogger.debug('ForWhom option $option already exists, skipping');
      }
    }

    AppLogger.info('Seeded predefined categories and for_whom options');
  }

  /// Migrate existing transaction categories and for_whom to reference system
  Future<void> _migrateTransactionCategoriesAndForWhom(Database db) async {
    final uuid = const Uuid();
    final now = DateTime.now().millisecondsSinceEpoch;

    AppLogger.info('Migrating transaction categories to reference system...');

    // Step 1: Get all unique categories from transactions
    final uniqueCategories = await db.rawQuery('''
      SELECT DISTINCT category 
      FROM transactions 
      WHERE category IS NOT NULL AND category != ''
    ''');

    AppLogger.info(
      'Found ${uniqueCategories.length} unique categories to migrate',
    );

    // Step 2: For each unique category, find or create in categories_v2
    final Map<String, String> categoryMapping = {};

    for (final row in uniqueCategories) {
      final categoryName = row['category'] as String;

      // Try to find existing category (case-insensitive)
      final existing = await db.rawQuery(
        '''
        SELECT id FROM categories_v2 
        WHERE LOWER(name) = LOWER(?)
      ''',
        [categoryName],
      );

      String categoryId;
      if (existing.isNotEmpty) {
        categoryId = existing.first['id'] as String;
      } else {
        // Create new custom category
        categoryId = uuid.v4();
        await db.insert('categories_v2', {
          'id': categoryId,
          'name': categoryName,
          'parent_category': 'Custom',
          'icon_name': 'category',
          'color_value': null,
          'is_custom': 1,
          'is_predefined': 0,
          'is_active': 1,
          'created_at': now,
        });
        AppLogger.debug('Created custom category: $categoryName');
      }

      categoryMapping[categoryName] = categoryId;
    }

    // Step 3: Update transactions with category IDs
    for (final entry in categoryMapping.entries) {
      await db.rawUpdate(
        '''
        UPDATE transactions 
        SET category_id = ? 
        WHERE category = ?
      ''',
        [entry.value, entry.key],
      );
    }

    AppLogger.info('Migrated ${categoryMapping.length} categories');

    // Step 4: Migrate for_whom options
    AppLogger.info('Migrating for_whom options to reference system...');

    final uniqueForWhom = await db.rawQuery('''
      SELECT DISTINCT for_whom 
      FROM transactions 
      WHERE for_whom IS NOT NULL AND for_whom != ''
    ''');

    AppLogger.info(
      'Found ${uniqueForWhom.length} unique for_whom options to migrate',
    );

    final Map<String, String> forWhomMapping = {};

    for (final row in uniqueForWhom) {
      final forWhomName = row['for_whom'] as String;

      // Try to find existing for_whom (case-insensitive)
      final existing = await db.rawQuery(
        '''
        SELECT id FROM for_whom_v2 
        WHERE LOWER(name) = LOWER(?)
      ''',
        [forWhomName],
      );

      String forWhomId;
      if (existing.isNotEmpty) {
        forWhomId = existing.first['id'] as String;
      } else {
        // Create new custom for_whom
        forWhomId = uuid.v4();
        await db.insert('for_whom_v2', {
          'id': forWhomId,
          'name': forWhomName,
          'color_value': null,
          'is_custom': 1,
          'is_predefined': 0,
          'is_active': 1,
          'created_at': now,
        });
        AppLogger.debug('Created custom for_whom: $forWhomName');
      }

      forWhomMapping[forWhomName] = forWhomId;
    }

    // Step 5: Update transactions with for_whom IDs
    for (final entry in forWhomMapping.entries) {
      await db.rawUpdate(
        '''
        UPDATE transactions 
        SET for_whom_id = ? 
        WHERE for_whom = ?
      ''',
        [entry.value, entry.key],
      );
    }

    AppLogger.info('Migrated ${forWhomMapping.length} for_whom options');
  }

  /// Verify v6 migration was successful
  Future<bool> _verifyV6Migration(Database db) async {
    AppLogger.info('Verifying v6 migration...');

    try {
      // Check 1: All transactions with category have category_id
      final transactionsWithCategory = Sqflite.firstIntValue(
        await db.rawQuery(
          "SELECT COUNT(*) FROM transactions WHERE category IS NOT NULL AND category != ''",
        ),
      );

      final transactionsWithCategoryId = Sqflite.firstIntValue(
        await db.rawQuery(
          'SELECT COUNT(*) FROM transactions WHERE category_id IS NOT NULL',
        ),
      );

      if (transactionsWithCategory != transactionsWithCategoryId) {
        AppLogger.error(
          'Category migration mismatch: $transactionsWithCategory vs $transactionsWithCategoryId',
        );
        return false;
      }

      // Check 2: All transactions with for_whom have for_whom_id
      final transactionsWithForWhom = Sqflite.firstIntValue(
        await db.rawQuery(
          "SELECT COUNT(*) FROM transactions WHERE for_whom IS NOT NULL AND for_whom != ''",
        ),
      );

      final transactionsWithForWhomId = Sqflite.firstIntValue(
        await db.rawQuery(
          'SELECT COUNT(*) FROM transactions WHERE for_whom_id IS NOT NULL',
        ),
      );

      if (transactionsWithForWhom != transactionsWithForWhomId) {
        AppLogger.error(
          'ForWhom migration mismatch: $transactionsWithForWhom vs $transactionsWithForWhomId',
        );
        return false;
      }

      // Check 3: Foreign key integrity (all IDs exist in their tables)
      final orphanedCategories = Sqflite.firstIntValue(
        await db.rawQuery('''
          SELECT COUNT(*) FROM transactions t
          WHERE t.category_id IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM categories_v2 c WHERE c.id = t.category_id)
        '''),
      );

      if (orphanedCategories! > 0) {
        AppLogger.error(
          'Found $orphanedCategories orphaned category references',
        );
        return false;
      }

      final orphanedForWhom = Sqflite.firstIntValue(
        await db.rawQuery('''
          SELECT COUNT(*) FROM transactions t
          WHERE t.for_whom_id IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM for_whom_v2 f WHERE f.id = t.for_whom_id)
        '''),
      );

      if (orphanedForWhom! > 0) {
        AppLogger.error('Found $orphanedForWhom orphaned for_whom references');
        return false;
      }

      // Check 4: Predefined categories and for_whom were seeded
      final predefinedCategoriesCount = Sqflite.firstIntValue(
        await db.rawQuery(
          'SELECT COUNT(*) FROM categories_v2 WHERE is_predefined = 1',
        ),
      );

      final predefinedForWhomCount = Sqflite.firstIntValue(
        await db.rawQuery(
          'SELECT COUNT(*) FROM for_whom_v2 WHERE is_predefined = 1',
        ),
      );

      AppLogger.info('''
        Migration verification results:
        - Transactions with category: $transactionsWithCategory
        - Transactions with category_id: $transactionsWithCategoryId
        - Transactions with for_whom: $transactionsWithForWhom
        - Transactions with for_whom_id: $transactionsWithForWhomId
        - Predefined categories: $predefinedCategoriesCount
        - Predefined for_whom: $predefinedForWhomCount
        - Orphaned category refs: $orphanedCategories
        - Orphaned for_whom refs: $orphanedForWhom
      ''');

      AppLogger.info('✅ Migration verification successful!');
      return true;
    } catch (e) {
      AppLogger.error('Migration verification failed: $e');
      return false;
    }
  }

  // ==================== CATEGORY ENTITY METHODS (V6) ====================

  /// Get all categories (both predefined and custom)
  Future<List<CategoryEntity>> getAllCategories({
    bool activeOnly = true,
  }) async {
    final db = await database;
    final whereClause = activeOnly ? 'is_active = ?' : null;
    final whereArgs = activeOnly ? [1] : null;

    final results = await db.query(
      'categories_v2',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'is_predefined DESC, name ASC',
    );

    return results.map((map) => CategoryEntity.fromMap(map)).toList();
  }

  /// Get category by ID
  Future<CategoryEntity?> getCategoryById(String id) async {
    final db = await database;
    final results = await db.query(
      'categories_v2',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return CategoryEntity.fromMap(results.first);
  }

  /// Get categories by parent category
  Future<List<CategoryEntity>> getCategoriesByParent(
    String parentCategory, {
    bool activeOnly = true,
  }) async {
    final db = await database;
    final whereClause = activeOnly
        ? 'parent_category = ? AND is_active = ?'
        : 'parent_category = ?';
    final whereArgs = activeOnly ? [parentCategory, 1] : [parentCategory];

    final results = await db.query(
      'categories_v2',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'name ASC',
    );

    return results.map((map) => CategoryEntity.fromMap(map)).toList();
  }

  /// Get active categories for dropdown (formatted for UI)
  Future<List<CategoryEntity>> getActiveCategoriesForDropdown() async {
    return getAllCategories(activeOnly: true);
  }

  /// Add a new category
  Future<String> addCategory(CategoryEntity category) async {
    final db = await database;
    await db.insert('categories_v2', category.toMap());
    AppLogger.info('Added category: ${category.name}');
    return category.id;
  }

  /// Update an existing category
  Future<void> updateCategory(CategoryEntity category) async {
    final db = await database;
    await db.update(
      'categories_v2',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
    AppLogger.info('Updated category: ${category.name}');
  }

  /// Delete a category (soft delete by setting is_active = false)
  Future<void> deleteCategory(String id) async {
    final db = await database;

    // Soft delete - set is_active to false
    await db.update(
      'categories_v2',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    AppLogger.info('Soft deleted category: $id');
  }

  /// Hard delete a category (only for custom categories with no transactions)
  Future<bool> hardDeleteCategory(String id) async {
    final db = await database;

    // Check if category is custom
    final category = await getCategoryById(id);
    if (category == null || !category.isCustom) {
      AppLogger.warning('Cannot hard delete predefined category: $id');
      return false;
    }

    // Check if any transactions reference this category
    final transactionCount = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM transactions WHERE category_id = ?',
        [id],
      ),
    );

    if (transactionCount! > 0) {
      AppLogger.warning(
        'Cannot delete category $id: $transactionCount transactions reference it',
      );
      return false;
    }

    // Safe to delete
    await db.delete('categories_v2', where: 'id = ?', whereArgs: [id]);
    AppLogger.info('Hard deleted category: $id');
    return true;
  }

  /// Find category by name (case-insensitive) or create if doesn't exist
  Future<CategoryEntity> findOrCreateCategory(
    String name, {
    String? parentCategory,
    String? iconName,
    int? colorValue,
  }) async {
    final db = await database;

    // Try to find existing category (case-insensitive)
    final existing = await db.rawQuery(
      '''
      SELECT * FROM categories_v2 
      WHERE LOWER(name) = LOWER(?) AND is_active = 1
      LIMIT 1
    ''',
      [name],
    );

    if (existing.isNotEmpty) {
      return CategoryEntity.fromMap(existing.first);
    }

    // Create new custom category
    final newCategory = CategoryEntity(
      id: const Uuid().v4(),
      name: name,
      parentCategory: parentCategory ?? 'Custom',
      iconName: iconName ?? 'category',
      colorValue: colorValue,
      isCustom: true,
      isPredefined: false,
      isActive: true,
      createdAt: DateTime.now(),
    );

    await addCategory(newCategory);
    return newCategory;
  }

  // ==================== FOR_WHOM ENTITY METHODS (V6) ====================

  /// Get all for_whom options (both predefined and custom)
  Future<List<ForWhomEntity>> getAllForWhomOptions({
    bool activeOnly = true,
  }) async {
    final db = await database;
    final whereClause = activeOnly ? 'is_active = ?' : null;
    final whereArgs = activeOnly ? [1] : null;

    final results = await db.query(
      'for_whom_v2',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'is_predefined DESC, name ASC',
    );

    return results.map((map) => ForWhomEntity.fromMap(map)).toList();
  }

  /// Get for_whom by ID
  Future<ForWhomEntity?> getForWhomById(String id) async {
    final db = await database;
    final results = await db.query(
      'for_whom_v2',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) return null;
    return ForWhomEntity.fromMap(results.first);
  }

  /// Get active for_whom options for dropdown
  Future<List<ForWhomEntity>> getActiveForWhomForDropdown() async {
    return getAllForWhomOptions(activeOnly: true);
  }

  /// Add a new for_whom option
  Future<String> addForWhom(ForWhomEntity forWhom) async {
    final db = await database;
    await db.insert('for_whom_v2', forWhom.toMap());
    AppLogger.info('Added for_whom: ${forWhom.name}');
    return forWhom.id;
  }

  /// Update an existing for_whom option
  Future<void> updateForWhom(ForWhomEntity forWhom) async {
    final db = await database;
    await db.update(
      'for_whom_v2',
      forWhom.toMap(),
      where: 'id = ?',
      whereArgs: [forWhom.id],
    );
    AppLogger.info('Updated for_whom: ${forWhom.name}');
  }

  /// Delete a for_whom option (soft delete)
  Future<void> deleteForWhom(String id) async {
    final db = await database;

    // Soft delete - set is_active to false
    await db.update(
      'for_whom_v2',
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    AppLogger.info('Soft deleted for_whom: $id');
  }

  /// Hard delete a for_whom option (only for custom with no transactions)
  Future<bool> hardDeleteForWhom(String id) async {
    final db = await database;

    // Check if for_whom is custom
    final forWhom = await getForWhomById(id);
    if (forWhom == null || !forWhom.isCustom) {
      AppLogger.warning('Cannot hard delete predefined for_whom: $id');
      return false;
    }

    // Check if any transactions reference this for_whom
    final transactionCount = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM transactions WHERE for_whom_id = ?',
        [id],
      ),
    );

    if (transactionCount! > 0) {
      AppLogger.warning(
        'Cannot delete for_whom $id: $transactionCount transactions reference it',
      );
      return false;
    }

    // Safe to delete
    await db.delete('for_whom_v2', where: 'id = ?', whereArgs: [id]);
    AppLogger.info('Hard deleted for_whom: $id');
    return true;
  }

  /// Find for_whom by name (case-insensitive) or create if doesn't exist
  Future<ForWhomEntity> findOrCreateForWhom(
    String name, {
    int? colorValue,
  }) async {
    final db = await database;

    // Try to find existing for_whom (case-insensitive)
    final existing = await db.rawQuery(
      '''
      SELECT * FROM for_whom_v2 
      WHERE LOWER(name) = LOWER(?) AND is_active = 1
      LIMIT 1
    ''',
      [name],
    );

    if (existing.isNotEmpty) {
      return ForWhomEntity.fromMap(existing.first);
    }

    // Create new custom for_whom
    final newForWhom = ForWhomEntity(
      id: const Uuid().v4(),
      name: name,
      colorValue: colorValue,
      isCustom: true,
      isPredefined: false,
      isActive: true,
      createdAt: DateTime.now(),
    );

    await addForWhom(newForWhom);
    return newForWhom;
  }

  // ==================== CUSTOM CATEGORIES METHODS ====================

  /// Get all custom categories
  Future<List<String>> getCustomCategories() async {
    final db = await database;
    final result = await db.query(
      'categories',
      columns: ['name'],
      where: 'is_custom = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );

    return result.map((row) => row['name'] as String).toList();
  }

  /// Add a custom category
  Future<void> addCustomCategory(String categoryName) async {
    final db = await database;

    // Check if category already exists
    final existing = await db.query(
      'categories',
      where: 'name = ?',
      whereArgs: [categoryName],
    );

    if (existing.isNotEmpty) {
      throw Exception('Category "$categoryName" already exists');
    }

    await db.insert('categories', {
      'id': const Uuid().v4(),
      'name': categoryName,
      'parent_category': 'Custom',
      'icon_name': 'category',
      'is_custom': 1,
    });

    AppLogger.info('Added custom category: $categoryName');
  }

  /// Delete a custom category
  Future<void> deleteCustomCategory(String categoryName) async {
    final db = await database;

    // Check if category is in use
    final transactionsUsingCategory = await db.query(
      'transactions',
      where: 'category = ?',
      whereArgs: [categoryName],
      limit: 1,
    );

    if (transactionsUsingCategory.isNotEmpty) {
      throw Exception(
        'Cannot delete category "$categoryName" because it is being used in transactions',
      );
    }

    await db.delete(
      'categories',
      where: 'name = ? AND is_custom = ?',
      whereArgs: [categoryName, 1],
    );

    AppLogger.info('Deleted custom category: $categoryName');
  }

  // ==================== CUSTOM FOR WHOM OPTIONS METHODS ====================

  /// Get all custom for_whom options
  Future<List<String>> getCustomForWhomOptions() async {
    final db = await database;

    // Create for_whom_options table if it doesn't exist
    await db.execute('''
      CREATE TABLE IF NOT EXISTS for_whom_options (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        is_custom INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL
      )
    ''');

    final result = await db.query(
      'for_whom_options',
      columns: ['name'],
      where: 'is_custom = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );

    return result.map((row) => row['name'] as String).toList();
  }

  /// Add a custom for_whom option
  Future<void> addCustomForWhomOption(String optionName) async {
    final db = await database;

    // Create table if it doesn't exist
    await db.execute('''
      CREATE TABLE IF NOT EXISTS for_whom_options (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        is_custom INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL
      )
    ''');

    try {
      await db.insert('for_whom_options', {
        'id': const Uuid().v4(),
        'name': optionName,
        'is_custom': 1,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      });

      AppLogger.info('Added custom for_whom option: $optionName');
    } catch (e) {
      throw Exception('For whom option "$optionName" already exists');
    }
  }

  /// Delete a custom for_whom option
  Future<void> deleteCustomForWhomOption(String optionName) async {
    final db = await database;

    // Check if option is in use
    final transactionsUsingOption = await db.query(
      'transactions',
      where: 'for_whom = ?',
      whereArgs: [optionName],
      limit: 1,
    );

    if (transactionsUsingOption.isNotEmpty) {
      throw Exception(
        'Cannot delete for whom option "$optionName" because it is being used in transactions',
      );
    }

    await db.delete(
      'for_whom_options',
      where: 'name = ? AND is_custom = ?',
      whereArgs: [optionName, 1],
    );

    AppLogger.info('Deleted custom for_whom option: $optionName');
  }
}
