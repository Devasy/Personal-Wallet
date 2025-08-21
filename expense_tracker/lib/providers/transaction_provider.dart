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
    String? forWhom,
    required bool isDebit,
    String? notes,
    DateTime? timestamp,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final transaction = Transaction(
        id: _uuid.v4(),
        accountId: accountId,
        description: description,
        amount: amount,
        originalCurrency: 'USD', // TODO: Get from account
        convertedAmount: amount,
        category: category,
        forWhom: forWhom,
        isDebit: isDebit,
        timestamp: timestamp ?? DateTime.now(),
        notes: notes,
      );

      await _databaseService.insertTransaction(transaction);
      await loadTransactions(); // Reload to get updated list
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
