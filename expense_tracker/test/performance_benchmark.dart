import 'dart:math';
import 'package:expense_tracker/services/database_service.dart';
import 'package:expense_tracker/services/optimization_config.dart';
import 'package:expense_tracker/models/transaction.dart';
import 'package:expense_tracker/models/account.dart';
import 'package:expense_tracker/models/currency.dart';
import 'package:expense_tracker/utils/logger.dart';

/// Performance benchmarking tool for database optimizations
/// Run this to measure actual performance improvements
class PerformanceBenchmark {
  final DatabaseService db;
  late String currencyCode;
  late String assetAccountId;
  late String debtAccountId;
  final Random random = Random();

  PerformanceBenchmark(this.db);

  /// Initialize test data
  Future<void> setup() async {
    AppLogger.info('🔧 Setting up benchmark test data...');

    // Create currency
    final currency = Currency(
      code: 'USD',
      name: 'US Dollar',
      symbol: '\$',
      exchangeRate: 1.0,
      isPrimary: true,
    );
    await db.insertCurrency(currency);
    currencyCode = currency.code;

    // Create asset account
    final assetAccount = Account(
      name: 'Benchmark Checking',
      balance: 10000.0,
      currencyCode: currencyCode,
      type: AccountType.cash,
      isAsset: true,
    );
    assetAccountId = await db.insertAccount(assetAccount);

    // Create debt account
    final debtAccount = Account(
      name: 'Benchmark Credit Card',
      balance: 2000.0,
      currencyCode: currencyCode,
      type: AccountType.creditCard,
      isAsset: false,
    );
    debtAccountId = await db.insertAccount(debtAccount);

    AppLogger.info('✅ Setup complete');
  }

  /// Clean up test data
  Future<void> cleanup() async {
    AppLogger.info('🧹 Cleaning up benchmark data...');
    // Note: You may need to add these methods to DatabaseService
    // For now, just disable optimizations
    OptimizationConfig.disableAll();
    AppLogger.info('✅ Cleanup complete');
  }

  /// Generate random transaction
  Transaction _generateTransaction(String accountId) {
    final types = [TransactionType.expense, TransactionType.income];
    final categories = ['Food', 'Transport', 'Shopping', 'Salary', 'Freelance'];

    return Transaction(
      title: 'Benchmark Transaction ${random.nextInt(1000)}',
      amount: random.nextDouble() * 200 + 10, // 10-210
      type: types[random.nextInt(types.length)],
      accountId: accountId,
      currencyCode: currencyCode,
      category: categories[random.nextInt(categories.length)],
      date: DateTime.now().subtract(Duration(days: random.nextInt(30))),
    );
  }

  /// Benchmark transaction insertion
  Future<BenchmarkResult> benchmarkInsert(
    int count, {
    bool useOptimization = false,
  }) async {
    if (useOptimization) {
      OptimizationConfig.enableAll();
    } else {
      OptimizationConfig.disableAll();
    }

    AppLogger.info(
      '📊 Benchmarking INSERT with ${useOptimization ? "optimization" : "no optimization"} ($count transactions)...',
    );

    final transactionIds = <String>[];
    final start = DateTime.now();

    for (int i = 0; i < count; i++) {
      final transaction = _generateTransaction(assetAccountId);
      final id = await db.insertTransaction(transaction);
      transactionIds.add(id);
    }

    final duration = DateTime.now().difference(start);
    final avgMs = duration.inMilliseconds / count;

    final result = BenchmarkResult(
      operation: 'INSERT',
      count: count,
      totalMs: duration.inMilliseconds,
      avgMs: avgMs,
      optimized: useOptimization,
    );

    result.log();
    return result;
  }

  /// Benchmark transaction update
  Future<BenchmarkResult> benchmarkUpdate(
    List<String> transactionIds, {
    bool useOptimization = false,
  }) async {
    if (useOptimization) {
      OptimizationConfig.enableAll();
    } else {
      OptimizationConfig.disableAll();
    }

    AppLogger.info(
      '📊 Benchmarking UPDATE with ${useOptimization ? "optimization" : "no optimization"} (${transactionIds.length} transactions)...',
    );

    final start = DateTime.now();

    for (final id in transactionIds) {
      final transaction = await db.getTransactionById(id);
      if (transaction != null) {
        final updated = transaction.copyWith(
          amount: transaction.amount + random.nextDouble() * 10,
        );
        await db.updateTransaction(updated);
      }
    }

    final duration = DateTime.now().difference(start);
    final avgMs = duration.inMilliseconds / transactionIds.length;

    final result = BenchmarkResult(
      operation: 'UPDATE',
      count: transactionIds.length,
      totalMs: duration.inMilliseconds,
      avgMs: avgMs,
      optimized: useOptimization,
    );

    result.log();
    return result;
  }

  /// Benchmark transaction deletion
  Future<BenchmarkResult> benchmarkDelete(
    List<String> transactionIds, {
    bool useOptimization = false,
  }) async {
    if (useOptimization) {
      OptimizationConfig.enableAll();
    } else {
      OptimizationConfig.disableAll();
    }

    AppLogger.info(
      '📊 Benchmarking DELETE with ${useOptimization ? "optimization" : "no optimization"} (${transactionIds.length} transactions)...',
    );

    final start = DateTime.now();

    for (final id in transactionIds) {
      await db.deleteTransaction(id);
    }

    final duration = DateTime.now().difference(start);
    final avgMs = duration.inMilliseconds / transactionIds.length;

    final result = BenchmarkResult(
      operation: 'DELETE',
      count: transactionIds.length,
      totalMs: duration.inMilliseconds,
      avgMs: avgMs,
      optimized: useOptimization,
    );

    result.log();
    return result;
  }

  /// Run complete benchmark suite
  Future<BenchmarkSuite> runFullBenchmark({
    int insertCount = 100,
    int updateCount = 50,
    int deleteCount = 50,
  }) async {
    AppLogger.info('🚀 Starting full benchmark suite...');
    AppLogger.info('   Insert: $insertCount transactions');
    AppLogger.info('   Update: $updateCount transactions');
    AppLogger.info('   Delete: $deleteCount transactions');

    final suite = BenchmarkSuite();

    // Phase 1: Unoptimized INSERT
    await cleanup();
    final unoptInsert = await benchmarkInsert(
      insertCount,
      useOptimization: false,
    );
    suite.addResult(unoptInsert);

    // Get transaction IDs for update/delete
    final transactions = await db.getAllTransactions();
    final unoptTransactionIds = transactions
        .take(updateCount)
        .map((t) => t.id!)
        .toList();

    // Phase 2: Unoptimized UPDATE
    final unoptUpdate = await benchmarkUpdate(
      unoptTransactionIds,
      useOptimization: false,
    );
    suite.addResult(unoptUpdate);

    // Phase 3: Unoptimized DELETE
    final deleteIds = transactions.take(deleteCount).map((t) => t.id!).toList();
    final unoptDelete = await benchmarkDelete(
      deleteIds,
      useOptimization: false,
    );
    suite.addResult(unoptDelete);

    AppLogger.info('---');

    // Phase 4: Optimized INSERT
    await cleanup();
    final optInsert = await benchmarkInsert(insertCount, useOptimization: true);
    suite.addResult(optInsert);

    // Get new transaction IDs
    final optTransactions = await db.getAllTransactions();
    final optTransactionIds = optTransactions
        .take(updateCount)
        .map((t) => t.id!)
        .toList();

    // Phase 5: Optimized UPDATE
    final optUpdate = await benchmarkUpdate(
      optTransactionIds,
      useOptimization: true,
    );
    suite.addResult(optUpdate);

    // Phase 6: Optimized DELETE
    final optDeleteIds = optTransactions
        .take(deleteCount)
        .map((t) => t.id!)
        .toList();
    final optDelete = await benchmarkDelete(
      optDeleteIds,
      useOptimization: true,
    );
    suite.addResult(optDelete);

    AppLogger.info('---');
    suite.logSummary();

    return suite;
  }
}

/// Single benchmark result
class BenchmarkResult {
  final String operation;
  final int count;
  final int totalMs;
  final double avgMs;
  final bool optimized;

  BenchmarkResult({
    required this.operation,
    required this.count,
    required this.totalMs,
    required this.avgMs,
    required this.optimized,
  });

  void log() {
    final prefix = optimized ? '⚡' : '🐌';
    AppLogger.info(
      '$prefix $operation (${optimized ? "OPT" : "STD"}): ${count}x in ${totalMs}ms (avg ${avgMs.toStringAsFixed(2)}ms)',
    );
  }
}

/// Collection of benchmark results
class BenchmarkSuite {
  final List<BenchmarkResult> results = [];

  void addResult(BenchmarkResult result) {
    results.add(result);
  }

  void logSummary() {
    AppLogger.info('📈 BENCHMARK SUMMARY');
    AppLogger.info('=' * 60);

    final groupedResults = <String, List<BenchmarkResult>>{};
    for (final result in results) {
      groupedResults.putIfAbsent(result.operation, () => []).add(result);
    }

    for (final operation in groupedResults.keys) {
      final operationResults = groupedResults[operation]!;
      final unoptimized = operationResults.firstWhere(
        (r) => !r.optimized,
        orElse: () => operationResults.first,
      );
      final optimized = operationResults.firstWhere(
        (r) => r.optimized,
        orElse: () => operationResults.first,
      );

      final speedup = unoptimized.avgMs / optimized.avgMs;

      AppLogger.info('');
      AppLogger.info('$operation:');
      AppLogger.info(
        '  Unoptimized: ${unoptimized.avgMs.toStringAsFixed(2)}ms avg',
      );
      AppLogger.info(
        '  Optimized:   ${optimized.avgMs.toStringAsFixed(2)}ms avg',
      );
      AppLogger.info(
        '  Speedup:     ${speedup.toStringAsFixed(2)}x faster! 🚀',
      );
    }

    AppLogger.info('');
    AppLogger.info('=' * 60);
  }

  Map<String, dynamic> toJson() {
    return {
      'results': results
          .map(
            (r) => {
              'operation': r.operation,
              'count': r.count,
              'totalMs': r.totalMs,
              'avgMs': r.avgMs,
              'optimized': r.optimized,
            },
          )
          .toList(),
    };
  }
}

/// Example usage
Future<void> main() async {
  final db = DatabaseService();
  final benchmark = PerformanceBenchmark(db);

  await benchmark.setup();

  // Run benchmark with custom counts
  final suite = await benchmark.runFullBenchmark(
    insertCount: 100,
    updateCount: 50,
    deleteCount: 50,
  );

  await benchmark.cleanup();

  AppLogger.info('✅ Benchmark complete!');
}
