import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';
import 'package:uuid/uuid.dart';

class TransactionProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<Transaction> _transactions = [];
  List<Transaction> _recentTransactions = [];
  bool _isLoading = false;
  String? _error;

  // Callback to notify account provider when balance needs update
  Function()? onBalanceChanged;

  List<Transaction> get transactions => _transactions;
  List<Transaction> get recentTransactions => _recentTransactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadTransactions({
    int? limit,
    int? offset,
    String? accountId,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      _transactions = await _databaseService.getTransactions(
        limit: limit,
        offset: offset,
        accountId: accountId,
        category: category,
        startDate: startDate,
        endDate: endDate,
      );

      // Load recent transactions (last 10)
      _recentTransactions = await _databaseService.getTransactions(limit: 10);

      notifyListeners();
    } catch (e) {
      _setError('Failed to load transactions: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTransaction({
    required String accountId,
    required String description,
    required double amount,
    required String category,
    String? categoryId, // New: Reference to categories_v2 table (UUID)
    String? forWhom,
    String? forWhomId, // New: Reference to for_whom_v2 table (UUID)
    required bool isDebit,
    String? notes,
    DateTime? timestamp,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      // Get account to fetch its currency
      final account = await _databaseService.getAccount(accountId);
      final accountCurrency = account?.currencyCode ?? 'USD'; // fallback to USD

      final transaction = Transaction(
        id: _uuid.v4(),
        accountId: accountId,
        description: description,
        amount: amount,
        originalCurrency: accountCurrency, // Use account's currency
        convertedAmount: amount,
        category: category,
        categoryId: categoryId,
        forWhom: forWhom,
        forWhomId: forWhomId,
        isDebit: isDebit,
        timestamp: timestamp ?? DateTime.now(),
        notes: notes,
      );

      await _databaseService.insertTransaction(transaction);
      await loadTransactions(); // Reload to get updated list

      // Notify account provider to refresh balances
      onBalanceChanged?.call();
    } catch (e) {
      _setError('Failed to add transaction: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.updateTransaction(transaction);
      await loadTransactions(); // Reload to get updated list

      // Notify account provider to refresh balances
      onBalanceChanged?.call();
    } catch (e) {
      _setError('Failed to update transaction: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteTransaction(String id) async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.deleteTransaction(id);
      await loadTransactions(); // Reload to get updated list

      // Notify account provider to refresh balances
      onBalanceChanged?.call();
    } catch (e) {
      _setError('Failed to delete transaction: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<Map<String, double>> getMonthlyData(DateTime month) async {
    try {
      return await _databaseService.getMonthlyData(month);
    } catch (e) {
      _setError('Failed to load monthly data: $e');
      return {'income': 0.0, 'expense': 0.0};
    }
  }

  Future<Map<String, double>> getCategoryBreakdown({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final transactions = await _databaseService.getTransactions(
        startDate:
            startDate ?? DateTime.now().subtract(const Duration(days: 30)),
        endDate: endDate ?? DateTime.now(),
      );

      final Map<String, double> categoryData = {};

      for (final transaction in transactions) {
        if (transaction.isDebit) {
          // Only count expenses
          categoryData[transaction.category] =
              (categoryData[transaction.category] ?? 0.0) +
              transaction.convertedAmount;
        }
      }

      return categoryData;
    } catch (e) {
      _setError('Failed to load category breakdown: $e');
      return {};
    }
  }

  Future<Map<String, double>> getForWhomBreakdown({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final transactions = await _databaseService.getTransactions(
        startDate:
            startDate ?? DateTime.now().subtract(const Duration(days: 30)),
        endDate: endDate ?? DateTime.now(),
      );

      final Map<String, double> forWhomData = {};

      for (final transaction in transactions) {
        if (transaction.isDebit) {
          // Only count expenses
          final forWhom = transaction.forWhom ?? 'Unknown';
          forWhomData[forWhom] =
              (forWhomData[forWhom] ?? 0.0) + transaction.convertedAmount;
        }
      }

      return forWhomData;
    } catch (e) {
      _setError('Failed to load for whom breakdown: $e');
      return {};
    }
  }

  Future<Map<String, double>> getMonthlyTrends({int monthsBack = 6}) async {
    try {
      final Map<String, double> monthlyData = {};
      final now = DateTime.now();

      for (int i = 0; i < monthsBack; i++) {
        final month = DateTime(now.year, now.month - i, 1);
        final monthEnd = DateTime(month.year, month.month + 1, 0, 23, 59, 59);

        final transactions = await _databaseService.getTransactions(
          startDate: month,
          endDate: monthEnd,
        );

        double totalExpenses = 0.0;
        for (final transaction in transactions) {
          if (transaction.isDebit) {
            totalExpenses += transaction.convertedAmount;
          }
        }

        final monthName = _getMonthName(month.month);
        monthlyData[monthName] = totalExpenses;
      }

      // Reverse to show oldest to newest
      final sortedEntries = monthlyData.entries.toList().reversed.toList();
      return Map.fromEntries(sortedEntries);
    } catch (e) {
      _setError('Failed to load monthly trends: $e');
      return {};
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    if (error != null) {
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Insert sample data for demo purposes
  Future<void> insertSampleData() async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.insertSampleData();
      // Reload transactions after inserting sample data
      await loadTransactions();
    } catch (e) {
      _setError('Failed to insert sample data: $e');
    } finally {
      _setLoading(false);
    }
  }
}
