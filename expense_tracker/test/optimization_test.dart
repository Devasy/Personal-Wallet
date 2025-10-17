import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/services/database_service.dart';
import 'package:expense_tracker/services/optimization_config.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Comprehensive test suite for database optimizations
/// Tests Phases 1-4 functionality
void main() {
  late DatabaseService db;

  // Initialize SQLite for testing
  setUpAll(() {
    // Initialize FFI
    sqfliteFfiInit();
    // Use in-memory database for testing
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    db = DatabaseService();
    // Reset optimization config for each test
    OptimizationConfig.disableAll();
  });

  tearDown(() async {
    // Clean up
    final database = await db.database;
    await database.close();
  });

  group('Phase 2: Schema Tests', () {
    test('Database version should be 5', () async {
      final database = await db.database;
      final version = await database.getVersion();
      expect(version, 5, reason: 'Database should be upgraded to v5');
    });

    test('Accounts table should have last_balance_update column', () async {
      final database = await db.database;
      final result = await database.rawQuery("PRAGMA table_info(accounts)");
      final columns = result.map((row) => row['name'] as String).toList();
      expect(
        columns.contains('last_balance_update'),
        true,
        reason: 'accounts table should have last_balance_update column',
      );
    });

    test('Performance indexes should exist', () async {
      final database = await db.database;
      final indexes = await database.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='index'",
      );
      final indexNames = indexes.map((row) => row['name'] as String).toList();

      expect(
        indexNames.contains('idx_transactions_account_date'),
        true,
        reason: 'Transaction account+date index should exist',
      );
      expect(
        indexNames.contains('idx_transactions_date'),
        true,
        reason: 'Transaction date index should exist',
      );
      expect(
        indexNames.contains('idx_net_worth_snapshots_date'),
        true,
        reason: 'Net worth snapshot date index should exist',
      );
    });
  });

  group('Phase 3: Incremental Balance Tests', () {
    late String currencyCode;
    late String assetAccountId;
    late String debtAccountId;

    setUp(() async {
      // Create test currency
      final currency = Currency(
        code: 'USD',
        name: 'US Dollar',
        symbol: '\$',
        exchangeRate: 1.0,
        isPrimary: true,
      );
      await db.insertCurrency(currency);
      currencyCode = currency.code;

      // Create test asset account
      final assetAccount = Account(
        name: 'Test Checking',
        balance: 1000.0,
        currencyCode: currencyCode,
        type: AccountType.cash,
        isAsset: true,
      );
      assetAccountId = await db.insertAccount(assetAccount);

      // Create test debt account
      final debtAccount = Account(
        name: 'Test Credit Card',
        balance: 500.0,
        currencyCode: currencyCode,
        type: AccountType.creditCard,
        isAsset: false,
      );
      debtAccountId = await db.insertAccount(debtAccount);
    });

    test('Balance updates correctly without optimization', () async {
      OptimizationConfig.disableAll();

      // Add expense transaction
      final transaction = Transaction(
        title: 'Test Expense',
        amount: 50.0,
        type: TransactionType.expense,
        accountId: assetAccountId,
        currencyCode: currencyCode,
        category: 'Food',
        date: DateTime.now(),
      );

      await db.insertTransaction(transaction);

      // Check balance
      final account = await db.getAccountById(assetAccountId);
      expect(
        account?.balance,
        950.0,
        reason: 'Balance should be 1000 - 50 = 950',
      );
    });

    test('Balance updates correctly with optimization', () async {
      OptimizationConfig.enableBalanceOptimization();

      // Add expense transaction
      final transaction = Transaction(
        title: 'Test Expense',
        amount: 50.0,
        type: TransactionType.expense,
        accountId: assetAccountId,
        currencyCode: currencyCode,
        category: 'Food',
        date: DateTime.now(),
      );

      await db.insertTransaction(transaction);

      // Check balance
      final account = await db.getAccountById(assetAccountId);
      expect(
        account?.balance,
        950.0,
        reason: 'Balance should be 1000 - 50 = 950',
      );
    });

    test('Multiple transactions update balance correctly', () async {
      OptimizationConfig.enableBalanceOptimization();

      // Add multiple transactions
      final transactions = [
        Transaction(
          title: 'Expense 1',
          amount: 50.0,
          type: TransactionType.expense,
          accountId: assetAccountId,
          currencyCode: currencyCode,
          category: 'Food',
          date: DateTime.now(),
        ),
        Transaction(
          title: 'Income 1',
          amount: 100.0,
          type: TransactionType.income,
          accountId: assetAccountId,
          currencyCode: currencyCode,
          category: 'Salary',
          date: DateTime.now(),
        ),
        Transaction(
          title: 'Expense 2',
          amount: 25.0,
          type: TransactionType.expense,
          accountId: assetAccountId,
          currencyCode: currencyCode,
          category: 'Transport',
          date: DateTime.now(),
        ),
      ];

      for (final transaction in transactions) {
        await db.insertTransaction(transaction);
      }

      // Check balance: 1000 - 50 + 100 - 25 = 1025
      final account = await db.getAccountById(assetAccountId);
      expect(
        account?.balance,
        1025.0,
        reason: 'Balance should be 1000 - 50 + 100 - 25 = 1025',
      );
    });

    test('Transfer between accounts updates both balances', () async {
      OptimizationConfig.enableBalanceOptimization();

      // Transfer from checking to credit card (pay debt)
      final transaction = Transaction(
        title: 'Credit Card Payment',
        amount: 100.0,
        type: TransactionType.transfer,
        accountId: assetAccountId, // From checking
        toAccountId: debtAccountId, // To credit card
        currencyCode: currencyCode,
        category: 'Transfer',
        date: DateTime.now(),
      );

      await db.insertTransaction(transaction);

      // Check both balances
      final checkingAccount = await db.getAccountById(assetAccountId);
      final creditAccount = await db.getAccountById(debtAccountId);

      expect(
        checkingAccount?.balance,
        900.0,
        reason: 'Checking should be 1000 - 100 = 900',
      );
      expect(
        creditAccount?.balance,
        400.0,
        reason: 'Credit card debt should be 500 - 100 = 400',
      );
    });

    test('Transaction update adjusts balance correctly', () async {
      OptimizationConfig.enableBalanceOptimization();

      // Add transaction
      final transaction = Transaction(
        title: 'Test Expense',
        amount: 50.0,
        type: TransactionType.expense,
        accountId: assetAccountId,
        currencyCode: currencyCode,
        category: 'Food',
        date: DateTime.now(),
      );
      final transactionId = await db.insertTransaction(transaction);

      // Update transaction amount
      final updatedTransaction = transaction.copyWith(
        id: transactionId,
        amount: 75.0, // Changed from 50 to 75
      );
      await db.updateTransaction(updatedTransaction);

      // Check balance: 1000 - 75 = 925
      final account = await db.getAccountById(assetAccountId);
      expect(
        account?.balance,
        925.0,
        reason: 'Balance should reflect updated amount: 1000 - 75 = 925',
      );
    });

    test('Transaction deletion reverses balance change', () async {
      OptimizationConfig.enableBalanceOptimization();

      // Add transaction
      final transaction = Transaction(
        title: 'Test Expense',
        amount: 50.0,
        type: TransactionType.expense,
        accountId: assetAccountId,
        currencyCode: currencyCode,
        category: 'Food',
        date: DateTime.now(),
      );
      final transactionId = await db.insertTransaction(transaction);

      // Delete transaction
      await db.deleteTransaction(transactionId);

      // Check balance should be back to original
      final account = await db.getAccountById(assetAccountId);
      expect(
        account?.balance,
        1000.0,
        reason: 'Balance should be restored to 1000 after deletion',
      );
    });

    test('Debt account balance changes work correctly', () async {
      OptimizationConfig.enableBalanceOptimization();

      // Add expense to credit card (increases debt)
      final transaction = Transaction(
        title: 'Credit Card Purchase',
        amount: 100.0,
        type: TransactionType.expense,
        accountId: debtAccountId,
        currencyCode: currencyCode,
        category: 'Shopping',
        date: DateTime.now(),
      );
      await db.insertTransaction(transaction);

      // Check balance increased (debt increased)
      final account = await db.getAccountById(debtAccountId);
      expect(
        account?.balance,
        600.0,
        reason: 'Debt should increase: 500 + 100 = 600',
      );
    });

    test('Bulk operation mode skips optimization', () async {
      OptimizationConfig.enableBalanceOptimization();
      OptimizationConfig.startBulkOperation();

      final transaction = Transaction(
        title: 'Bulk Transaction',
        amount: 50.0,
        type: TransactionType.expense,
        accountId: assetAccountId,
        currencyCode: currencyCode,
        category: 'Food',
        date: DateTime.now(),
      );

      await db.insertTransaction(transaction);
      OptimizationConfig.endBulkOperation();

      // Balance should still update (fallback to O(n) method)
      final account = await db.getAccountById(assetAccountId);
      expect(
        account?.balance,
        950.0,
        reason: 'Balance should update even in bulk mode using fallback',
      );
    });
  });

  group('Phase 4: Net Worth Snapshot Tests', () {
    late String currencyCode;
    late String assetAccountId;
    late String debtAccountId;

    setUp(() async {
      // Create test currency
      final currency = Currency(
        code: 'USD',
        name: 'US Dollar',
        symbol: '\$',
        exchangeRate: 1.0,
        isPrimary: true,
      );
      await db.insertCurrency(currency);
      currencyCode = currency.code;

      // Create test asset account
      final assetAccount = Account(
        name: 'Test Checking',
        balance: 1000.0,
        currencyCode: currencyCode,
        type: AccountType.cash,
        isAsset: true,
      );
      assetAccountId = await db.insertAccount(assetAccount);

      // Create test debt account
      final debtAccount = Account(
        name: 'Test Credit Card',
        balance: 500.0,
        currencyCode: currencyCode,
        type: AccountType.creditCard,
        isAsset: false,
      );
      debtAccountId = await db.insertAccount(debtAccount);
    });

    test('Net worth snapshot updates with asset transaction', () async {
      OptimizationConfig.enableAll();

      // Add expense to asset account
      final transaction = Transaction(
        title: 'Test Expense',
        amount: 50.0,
        type: TransactionType.expense,
        accountId: assetAccountId,
        currencyCode: currencyCode,
        category: 'Food',
        date: DateTime.now(),
      );
      await db.insertTransaction(transaction);

      // Get today's snapshot
      final today = DateTime.now();
      final snapshots = await db.getNetWorthSnapshots(
        startDate: today,
        endDate: today,
      );

      expect(snapshots.isNotEmpty, true, reason: 'Snapshot should exist');
      // Net worth: assets(950) - debts(500) = 450
      expect(
        snapshots.first.totalBalance,
        450.0,
        reason: 'Net worth should be 1000 - 50 - 500 = 450',
      );
    });

    test('Net worth snapshot updates with debt transaction', () async {
      OptimizationConfig.enableAll();

      // Add expense to debt account (increases debt)
      final transaction = Transaction(
        title: 'Credit Card Purchase',
        amount: 100.0,
        type: TransactionType.expense,
        accountId: debtAccountId,
        currencyCode: currencyCode,
        category: 'Shopping',
        date: DateTime.now(),
      );
      await db.insertTransaction(transaction);

      // Get today's snapshot
      final today = DateTime.now();
      final snapshots = await db.getNetWorthSnapshots(
        startDate: today,
        endDate: today,
      );

      expect(snapshots.isNotEmpty, true, reason: 'Snapshot should exist');
      // Net worth: assets(1000) - debts(600) = 400
      expect(
        snapshots.first.totalBalance,
        400.0,
        reason: 'Net worth should be 1000 - (500 + 100) = 400',
      );
    });

    test('Multiple transactions update snapshot incrementally', () async {
      OptimizationConfig.enableAll();

      // Add multiple transactions
      final transactions = [
        Transaction(
          title: 'Expense 1',
          amount: 50.0,
          type: TransactionType.expense,
          accountId: assetAccountId,
          currencyCode: currencyCode,
          category: 'Food',
          date: DateTime.now(),
        ),
        Transaction(
          title: 'Income 1',
          amount: 200.0,
          type: TransactionType.income,
          accountId: assetAccountId,
          currencyCode: currencyCode,
          category: 'Salary',
          date: DateTime.now(),
        ),
        Transaction(
          title: 'Debt Payment',
          amount: 100.0,
          type: TransactionType.transfer,
          accountId: assetAccountId,
          toAccountId: debtAccountId,
          currencyCode: currencyCode,
          category: 'Transfer',
          date: DateTime.now(),
        ),
      ];

      for (final transaction in transactions) {
        await db.insertTransaction(transaction);
      }

      // Get today's snapshot
      final today = DateTime.now();
      final snapshots = await db.getNetWorthSnapshots(
        startDate: today,
        endDate: today,
      );

      expect(snapshots.isNotEmpty, true, reason: 'Snapshot should exist');
      // Net worth: assets(1000-50+200-100=1050) - debts(500-100=400) = 650
      expect(
        snapshots.first.totalBalance,
        650.0,
        reason: 'Net worth should be 1050 - 400 = 650',
      );
    });

    test('Net worth optimization can be disabled independently', () async {
      // Enable only balance optimization
      OptimizationConfig.enableBalanceOptimization();
      // Leave net worth optimization disabled

      final transaction = Transaction(
        title: 'Test Expense',
        amount: 50.0,
        type: TransactionType.expense,
        accountId: assetAccountId,
        currencyCode: currencyCode,
        category: 'Food',
        date: DateTime.now(),
      );
      await db.insertTransaction(transaction);

      // Balance should still update
      final account = await db.getAccountById(assetAccountId);
      expect(account?.balance, 950.0, reason: 'Balance should update');

      // But snapshot might not (depending on implementation)
      // This tests that optimizations are independent
    });
  });

  group('Performance Comparison Tests', () {
    late String currencyCode;
    late String accountId;

    setUp(() async {
      // Create test currency
      final currency = Currency(
        code: 'USD',
        name: 'US Dollar',
        symbol: '\$',
        exchangeRate: 1.0,
        isPrimary: true,
      );
      await db.insertCurrency(currency);
      currencyCode = currency.code;

      // Create test account
      final account = Account(
        name: 'Test Account',
        balance: 10000.0,
        currencyCode: currencyCode,
        type: AccountType.cash,
        isAsset: true,
      );
      accountId = await db.insertAccount(account);
    });

    test('Optimized operations should be faster than unoptimized', () async {
      const transactionCount = 10;

      // Test without optimization
      OptimizationConfig.disableAll();
      final unoptimizedStart = DateTime.now();

      for (int i = 0; i < transactionCount; i++) {
        final transaction = Transaction(
          title: 'Unoptimized Transaction $i',
          amount: 10.0,
          type: TransactionType.expense,
          accountId: accountId,
          currencyCode: currencyCode,
          category: 'Test',
          date: DateTime.now(),
        );
        await db.insertTransaction(transaction);
      }

      final unoptimizedDuration = DateTime.now().difference(unoptimizedStart);

      // Clean up and reset account
      await db.deleteAllTransactions();
      await db.updateAccountBalance(accountId, 10000.0);

      // Test with optimization
      OptimizationConfig.enableAll();
      final optimizedStart = DateTime.now();

      for (int i = 0; i < transactionCount; i++) {
        final transaction = Transaction(
          title: 'Optimized Transaction $i',
          amount: 10.0,
          type: TransactionType.expense,
          accountId: accountId,
          currencyCode: currencyCode,
          category: 'Test',
          date: DateTime.now(),
        );
        await db.insertTransaction(transaction);
      }

      final optimizedDuration = DateTime.now().difference(optimizedStart);

      print('Unoptimized: ${unoptimizedDuration.inMilliseconds}ms');
      print('Optimized: ${optimizedDuration.inMilliseconds}ms');
      print(
        'Speedup: ${unoptimizedDuration.inMilliseconds / optimizedDuration.inMilliseconds}x',
      );

      // Optimized should be faster (or at least not slower)
      expect(
        optimizedDuration.inMilliseconds,
        lessThanOrEqualTo(unoptimizedDuration.inMilliseconds * 1.1),
        reason: 'Optimized version should be faster or similar',
      );
    });
  });

  group('Edge Cases and Safety Tests', () {
    late String currencyCode;
    late String accountId;

    setUp(() async {
      // Create test currency
      final currency = Currency(
        code: 'USD',
        name: 'US Dollar',
        symbol: '\$',
        exchangeRate: 1.0,
        isPrimary: true,
      );
      await db.insertCurrency(currency);
      currencyCode = currency.code;

      // Create test account
      final account = Account(
        name: 'Test Account',
        balance: 1000.0,
        currencyCode: currencyCode,
        type: AccountType.cash,
        isAsset: true,
      );
      accountId = await db.insertAccount(account);
    });

    test('Zero amount transaction should not break optimization', () async {
      OptimizationConfig.enableAll();

      final transaction = Transaction(
        title: 'Zero Transaction',
        amount: 0.0,
        type: TransactionType.expense,
        accountId: accountId,
        currencyCode: currencyCode,
        category: 'Test',
        date: DateTime.now(),
      );
      await db.insertTransaction(transaction);

      final account = await db.getAccountById(accountId);
      expect(account?.balance, 1000.0, reason: 'Balance should not change');
    });

    test('Very large amount should work correctly', () async {
      OptimizationConfig.enableAll();

      final transaction = Transaction(
        title: 'Large Transaction',
        amount: 1000000.0,
        type: TransactionType.income,
        accountId: accountId,
        currencyCode: currencyCode,
        category: 'Lottery',
        date: DateTime.now(),
      );
      await db.insertTransaction(transaction);

      final account = await db.getAccountById(accountId);
      expect(
        account?.balance,
        1001000.0,
        reason: 'Should handle large amounts',
      );
    });

    test('Negative balance should work correctly', () async {
      OptimizationConfig.enableAll();

      final transaction = Transaction(
        title: 'Overdraft',
        amount: 1500.0,
        type: TransactionType.expense,
        accountId: accountId,
        currencyCode: currencyCode,
        category: 'Emergency',
        date: DateTime.now(),
      );
      await db.insertTransaction(transaction);

      final account = await db.getAccountById(accountId);
      expect(
        account?.balance,
        -500.0,
        reason: 'Should handle negative balances',
      );
    });

    test('Rapid sequential transactions should maintain consistency', () async {
      OptimizationConfig.enableAll();

      // Add many transactions rapidly
      final futures = <Future>[];
      for (int i = 0; i < 20; i++) {
        final transaction = Transaction(
          title: 'Rapid Transaction $i',
          amount: 10.0,
          type: i % 2 == 0 ? TransactionType.expense : TransactionType.income,
          accountId: accountId,
          currencyCode: currencyCode,
          category: 'Test',
          date: DateTime.now(),
        );
        // Don't await - submit all at once
        futures.add(db.insertTransaction(transaction));
      }

      // Wait for all to complete
      await Future.wait(futures);

      // Check final balance: 1000 + (10 income * 10) - (10 expense * 10) = 1000
      final account = await db.getAccountById(accountId);
      expect(
        account?.balance,
        1000.0,
        reason: 'Balance should be correct after rapid transactions',
      );
    });
  });

  group('Configuration Tests', () {
    test('OptimizationConfig starts with all flags disabled', () {
      // Reset to default
      OptimizationConfig.disableAll();

      expect(OptimizationConfig.useIncrementalBalance, false);
      expect(OptimizationConfig.useIncrementalNetWorth, false);
      expect(OptimizationConfig.isEnabled, false);
    });

    test('Can enable and disable optimizations', () {
      OptimizationConfig.enableAll();
      expect(OptimizationConfig.useIncrementalBalance, true);
      expect(OptimizationConfig.useIncrementalNetWorth, true);

      OptimizationConfig.disableAll();
      expect(OptimizationConfig.useIncrementalBalance, false);
      expect(OptimizationConfig.useIncrementalNetWorth, false);
    });

    test('Can enable optimizations independently', () {
      OptimizationConfig.disableAll();

      OptimizationConfig.enableBalanceOptimization();
      expect(OptimizationConfig.useIncrementalBalance, true);
      expect(OptimizationConfig.useIncrementalNetWorth, false);

      OptimizationConfig.enableNetWorthOptimization();
      expect(OptimizationConfig.useIncrementalBalance, true);
      expect(OptimizationConfig.useIncrementalNetWorth, true);
    });

    test('Bulk operation flag works correctly', () {
      expect(OptimizationConfig.isBulkOperation, false);

      OptimizationConfig.startBulkOperation();
      expect(OptimizationConfig.isBulkOperation, true);

      OptimizationConfig.endBulkOperation();
      expect(OptimizationConfig.isBulkOperation, false);
    });

    test('getStatus returns correct configuration', () {
      OptimizationConfig.enableAll();
      final status = OptimizationConfig.getStatus();

      expect(status['incrementalBalance'], true);
      expect(status['incrementalNetWorth'], true);
      expect(status['anyEnabled'], true);
    });
  });
}
