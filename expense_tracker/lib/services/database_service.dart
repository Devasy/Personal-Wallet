import 'dart:async';
import 'package:sqflite/sqflite.dart' hide Transaction;
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import '../models/currency.dart';
import '../utils/logger.dart';

class DatabaseService {
  static const _databaseName = 'expense_tracker.db';
  static const _databaseVersion = 2;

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

    // Update account balance
    await _updateAccountBalance(transaction.accountId);

    return transaction.id;
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final db = await database;
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );

    // Update account balance
    await _updateAccountBalance(transaction.accountId);
  }

  Future<void> deleteTransaction(String id) async {
    final db = await database;
    final transaction = await getTransaction(id);

    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);

    if (transaction != null) {
      // Update account balance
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
}
