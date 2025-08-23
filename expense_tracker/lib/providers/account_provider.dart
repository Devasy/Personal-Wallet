import 'package:flutter/foundation.dart';
import '../models/account.dart';
import '../services/database_service.dart';
import 'package:uuid/uuid.dart';

class AccountProvider with ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  List<Account> _accounts = [];
  Account? _defaultAccount;
  double _netWorth = 0.0;
  bool _isLoading = false;
  String? _error;

  List<Account> get accounts => _accounts;
  Account? get defaultAccount => _defaultAccount;
  double get netWorth => _netWorth;
  double get totalBalance =>
      _accounts.fold(0.0, (sum, account) => sum + account.balance);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadAccounts() async {
    _setLoading(true);
    _setError(null);

    try {
      _accounts = await _databaseService.getAccounts();
      _defaultAccount = await _databaseService.getDefaultAccount();
      _netWorth = await _databaseService.getNetWorth();

      notifyListeners();
    } catch (e) {
      _setError('Failed to load accounts: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addAccount({
    required String name,
    required AccountType type,
    required double initialBalance,
    required String currencyCode,
    required int color,
    bool isDebt = false,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final account = Account(
        id: _uuid.v4(),
        name: name,
        type: type,
        balance: initialBalance,
        initialBalance: initialBalance,
        currencyCode: currencyCode,
        color: color,
        createdAt: DateTime.now(),
        isDebt: isDebt,
      );

      await _databaseService.insertAccount(account);
      await loadAccounts(); // Reload to get updated list
    } catch (e) {
      _setError('Failed to add account: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateAccount(Account account) async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.updateAccount(account);
      await loadAccounts(); // Reload to get updated list
    } catch (e) {
      _setError('Failed to update account: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteAccount(String id) async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.deleteAccount(id);
      await loadAccounts(); // Reload to get updated list
    } catch (e) {
      _setError('Failed to delete account: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Insert an Account exactly as provided (used for CSV imports to keep IDs stable)
  Future<void> addAccountExact(Account account) async {
    _setLoading(true);
    _setError(null);

    try {
      // If an account with the same name (case-insensitive) already exists, prefer updating that
      final existingIndex = _accounts.indexWhere(
        (a) => a.name.toLowerCase().trim() == account.name.toLowerCase().trim(),
      );

      if (existingIndex != -1) {
        // Account exists, update it
        final existing = _accounts[existingIndex];
        final updated = existing.copyWith(
          name: account.name,
          type: account.type,
          // Don't update balance here - it will be set by CSV import later
          currencyCode: account.currencyCode,
          color: account.color,
          isActive: true,
          isDebt: account.isDebt,
        );
        await _databaseService.updateAccount(updated);
      } else {
        // Account doesn't exist, create new one
        await _databaseService.insertAccount(account);
      }

      await loadAccounts();
    } catch (e) {
      _setError('Failed to add imported account: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> cleanupDatabase() async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.cleanupDatabase();
      await loadAccounts();
    } catch (e) {
      _setError('Failed to cleanup database: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> removeDuplicateAccounts() async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.removeDuplicateAccounts();
      await loadAccounts();
    } catch (e) {
      _setError('Failed to remove duplicate accounts: $e');
    } finally {
      _setLoading(false);
    }
  }

  Account? getAccountByNameIgnoreCase(String name) {
    try {
      return _accounts.firstWhere(
        (a) => a.name.toLowerCase().trim() == name.toLowerCase().trim(),
      );
    } catch (_) {
      return null;
    }
  }

  Account? getAccountById(String id) {
    try {
      return _accounts.firstWhere((account) => account.id == id);
    } catch (e) {
      return null;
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
}
