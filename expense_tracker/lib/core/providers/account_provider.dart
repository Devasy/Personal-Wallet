import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/account.dart';
import '../../services/database_service.dart';
import 'package:uuid/uuid.dart';

part 'account_provider.g.dart';

/// AccountNotifier - Riverpod Migration
/// 
/// Replaces old AccountProvider (202 lines with ChangeNotifier)
/// 
/// Key Improvements:
/// - AsyncNotifier pattern for automatic state management
/// - No manual loading/error state variables needed
/// - AsyncValue.guard() for automatic error handling
/// - Type-safe with code generation
/// - Immutable state updates
///
/// Usage:
/// ```dart
/// // Watch all accounts
/// final accountsAsync = ref.watch(accountNotifierProvider);
/// 
/// // Get default account
/// final defaultAsync = ref.watch(defaultAccountProvider);
/// 
/// // Add account
/// await ref.read(accountNotifierProvider.notifier).addAccount(...);
/// 
/// // Refresh
/// ref.invalidate(accountNotifierProvider);
/// ```
@riverpod
class AccountNotifier extends _$AccountNotifier {
  final DatabaseService _databaseService = DatabaseService();
  final Uuid _uuid = const Uuid();

  @override
  FutureOr<List<Account>> build() async {
    return await _fetchAccounts();
  }

  Future<List<Account>> _fetchAccounts() async {
    return await _databaseService.getAccounts();
  }

  /// Add a new account
  Future<void> addAccount({
    required String name,
    required AccountType type,
    required double initialBalance,
    required String currencyCode,
    required int color,
    bool isDebt = false,
  }) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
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
      return await _fetchAccounts();
    });
  }

  /// Update an existing account
  Future<void> updateAccount(Account account) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      await _databaseService.updateAccount(account);
      return await _fetchAccounts();
    });
  }

  /// Delete an account
  Future<void> deleteAccount(String id) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      await _databaseService.deleteAccount(id);
      return await _fetchAccounts();
    });
  }

  /// Update account balance
  Future<void> updateAccountBalance(String accountId, double newBalance) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final accounts = await _fetchAccounts();
      final accountIndex = accounts.indexWhere((a) => a.id == accountId);
      
      if (accountIndex == -1) {
        throw Exception('Account not found');
      }

      final updatedAccount = accounts[accountIndex].copyWith(
        balance: newBalance,
      );

      await _databaseService.updateAccount(updatedAccount);
      return await _fetchAccounts();
    });
  }

  /// Get account by ID from current state
  Account? getAccountById(String id) {
    return state.value?.firstWhere(
      (account) => account.id == id,
      orElse: () => throw Exception('Account not found'),
    );
  }
}

/// Provider for default account
@riverpod
Future<Account?> defaultAccount(DefaultAccountRef ref) async {
  final databaseService = DatabaseService();
  return await databaseService.getDefaultAccount();
}

/// Provider for net worth (sum of all account balances)
@riverpod
Future<double> netWorth(NetWorthRef ref) async {
  final accounts = await ref.watch(accountNotifierProvider.future);
  return accounts.fold<double>(0.0, (sum, account) => sum + account.balance);
}

/// Provider for total balance (same as net worth, kept for compatibility)
@riverpod
Future<double> totalBalance(TotalBalanceRef ref) async {
  return ref.watch(netWorthProvider.future);
}

/// Provider for accounts by type
@riverpod
Future<List<Account>> accountsByType(
  AccountsByTypeRef ref,
  AccountType type,
) async {
  final accountsAsync = ref.watch(accountNotifierProvider);
  
  return accountsAsync.when(
    data: (accounts) {
      return accounts.where((account) => account.type == type).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
}

/// Provider for debt accounts
@riverpod
Future<List<Account>> debtAccounts(DebtAccountsRef ref) async {
  final accountsAsync = ref.watch(accountNotifierProvider);
  
  return accountsAsync.when(
    data: (accounts) {
      return accounts.where((account) => account.isDebt).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
}

/// Provider for non-debt accounts
@riverpod
Future<List<Account>> nonDebtAccounts(NonDebtAccountsRef ref) async {
  final accountsAsync = ref.watch(accountNotifierProvider);
  
  return accountsAsync.when(
    data: (accounts) {
      return accounts.where((account) => !account.isDebt).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
}

/// Provider for accounts by currency
@riverpod
Future<List<Account>> accountsByCurrency(
  AccountsByCurrencyRef ref,
  String currencyCode,
) async {
  final accountsAsync = ref.watch(accountNotifierProvider);
  
  return accountsAsync.when(
    data: (accounts) {
      return accounts
          .where((account) => account.currencyCode == currencyCode)
          .toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
}
