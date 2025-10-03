// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$defaultAccountHash() => r'20ef51f68af241d13452cd766c043fbfe1fcad66';

/// Provider for default account
///
/// Copied from [defaultAccount].
@ProviderFor(defaultAccount)
final defaultAccountProvider = AutoDisposeFutureProvider<Account?>.internal(
  defaultAccount,
  name: r'defaultAccountProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$defaultAccountHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DefaultAccountRef = AutoDisposeFutureProviderRef<Account?>;
String _$netWorthHash() => r'2cd68f86fef1e3c396af8839bc09b488b2eb883c';

/// Provider for net worth (sum of all account balances)
///
/// Copied from [netWorth].
@ProviderFor(netWorth)
final netWorthProvider = AutoDisposeFutureProvider<double>.internal(
  netWorth,
  name: r'netWorthProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$netWorthHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef NetWorthRef = AutoDisposeFutureProviderRef<double>;
String _$totalBalanceHash() => r'1a3dcf9c87f4e06149c4dc4f25cda6221eea1dd5';

/// Provider for total balance (same as net worth, kept for compatibility)
///
/// Copied from [totalBalance].
@ProviderFor(totalBalance)
final totalBalanceProvider = AutoDisposeFutureProvider<double>.internal(
  totalBalance,
  name: r'totalBalanceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$totalBalanceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef TotalBalanceRef = AutoDisposeFutureProviderRef<double>;
String _$accountsByTypeHash() => r'070dd91a09001abfed52e8ed2a22d5e06cf9a214';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// Provider for accounts by type
///
/// Copied from [accountsByType].
@ProviderFor(accountsByType)
const accountsByTypeProvider = AccountsByTypeFamily();

/// Provider for accounts by type
///
/// Copied from [accountsByType].
class AccountsByTypeFamily extends Family<AsyncValue<List<Account>>> {
  /// Provider for accounts by type
  ///
  /// Copied from [accountsByType].
  const AccountsByTypeFamily();

  /// Provider for accounts by type
  ///
  /// Copied from [accountsByType].
  AccountsByTypeProvider call(AccountType type) {
    return AccountsByTypeProvider(type);
  }

  @override
  AccountsByTypeProvider getProviderOverride(
    covariant AccountsByTypeProvider provider,
  ) {
    return call(provider.type);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'accountsByTypeProvider';
}

/// Provider for accounts by type
///
/// Copied from [accountsByType].
class AccountsByTypeProvider extends AutoDisposeFutureProvider<List<Account>> {
  /// Provider for accounts by type
  ///
  /// Copied from [accountsByType].
  AccountsByTypeProvider(AccountType type)
    : this._internal(
        (ref) => accountsByType(ref as AccountsByTypeRef, type),
        from: accountsByTypeProvider,
        name: r'accountsByTypeProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$accountsByTypeHash,
        dependencies: AccountsByTypeFamily._dependencies,
        allTransitiveDependencies:
            AccountsByTypeFamily._allTransitiveDependencies,
        type: type,
      );

  AccountsByTypeProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.type,
  }) : super.internal();

  final AccountType type;

  @override
  Override overrideWith(
    FutureOr<List<Account>> Function(AccountsByTypeRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AccountsByTypeProvider._internal(
        (ref) => create(ref as AccountsByTypeRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        type: type,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Account>> createElement() {
    return _AccountsByTypeProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AccountsByTypeProvider && other.type == type;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, type.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AccountsByTypeRef on AutoDisposeFutureProviderRef<List<Account>> {
  /// The parameter `type` of this provider.
  AccountType get type;
}

class _AccountsByTypeProviderElement
    extends AutoDisposeFutureProviderElement<List<Account>>
    with AccountsByTypeRef {
  _AccountsByTypeProviderElement(super.provider);

  @override
  AccountType get type => (origin as AccountsByTypeProvider).type;
}

String _$debtAccountsHash() => r'64ce085b0f302533c4cc8ef8c2dbf109826d5a67';

/// Provider for debt accounts
///
/// Copied from [debtAccounts].
@ProviderFor(debtAccounts)
final debtAccountsProvider = AutoDisposeFutureProvider<List<Account>>.internal(
  debtAccounts,
  name: r'debtAccountsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$debtAccountsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DebtAccountsRef = AutoDisposeFutureProviderRef<List<Account>>;
String _$nonDebtAccountsHash() => r'6e0ddc84e736572c951d5ecff531be4ff2235a22';

/// Provider for non-debt accounts
///
/// Copied from [nonDebtAccounts].
@ProviderFor(nonDebtAccounts)
final nonDebtAccountsProvider =
    AutoDisposeFutureProvider<List<Account>>.internal(
      nonDebtAccounts,
      name: r'nonDebtAccountsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$nonDebtAccountsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef NonDebtAccountsRef = AutoDisposeFutureProviderRef<List<Account>>;
String _$accountsByCurrencyHash() =>
    r'16c7416141d4e05ca00eb4eede03bf11612cb6ec';

/// Provider for accounts by currency
///
/// Copied from [accountsByCurrency].
@ProviderFor(accountsByCurrency)
const accountsByCurrencyProvider = AccountsByCurrencyFamily();

/// Provider for accounts by currency
///
/// Copied from [accountsByCurrency].
class AccountsByCurrencyFamily extends Family<AsyncValue<List<Account>>> {
  /// Provider for accounts by currency
  ///
  /// Copied from [accountsByCurrency].
  const AccountsByCurrencyFamily();

  /// Provider for accounts by currency
  ///
  /// Copied from [accountsByCurrency].
  AccountsByCurrencyProvider call(String currencyCode) {
    return AccountsByCurrencyProvider(currencyCode);
  }

  @override
  AccountsByCurrencyProvider getProviderOverride(
    covariant AccountsByCurrencyProvider provider,
  ) {
    return call(provider.currencyCode);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'accountsByCurrencyProvider';
}

/// Provider for accounts by currency
///
/// Copied from [accountsByCurrency].
class AccountsByCurrencyProvider
    extends AutoDisposeFutureProvider<List<Account>> {
  /// Provider for accounts by currency
  ///
  /// Copied from [accountsByCurrency].
  AccountsByCurrencyProvider(String currencyCode)
    : this._internal(
        (ref) => accountsByCurrency(ref as AccountsByCurrencyRef, currencyCode),
        from: accountsByCurrencyProvider,
        name: r'accountsByCurrencyProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$accountsByCurrencyHash,
        dependencies: AccountsByCurrencyFamily._dependencies,
        allTransitiveDependencies:
            AccountsByCurrencyFamily._allTransitiveDependencies,
        currencyCode: currencyCode,
      );

  AccountsByCurrencyProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.currencyCode,
  }) : super.internal();

  final String currencyCode;

  @override
  Override overrideWith(
    FutureOr<List<Account>> Function(AccountsByCurrencyRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: AccountsByCurrencyProvider._internal(
        (ref) => create(ref as AccountsByCurrencyRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        currencyCode: currencyCode,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Account>> createElement() {
    return _AccountsByCurrencyProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is AccountsByCurrencyProvider &&
        other.currencyCode == currencyCode;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, currencyCode.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin AccountsByCurrencyRef on AutoDisposeFutureProviderRef<List<Account>> {
  /// The parameter `currencyCode` of this provider.
  String get currencyCode;
}

class _AccountsByCurrencyProviderElement
    extends AutoDisposeFutureProviderElement<List<Account>>
    with AccountsByCurrencyRef {
  _AccountsByCurrencyProviderElement(super.provider);

  @override
  String get currencyCode =>
      (origin as AccountsByCurrencyProvider).currencyCode;
}

String _$accountNotifierHash() => r'a617129b876fd979429bae2b2700a5d7e31e5f43';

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
///
/// Copied from [AccountNotifier].
@ProviderFor(AccountNotifier)
final accountNotifierProvider =
    AutoDisposeAsyncNotifierProvider<AccountNotifier, List<Account>>.internal(
      AccountNotifier.new,
      name: r'accountNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$accountNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$AccountNotifier = AutoDisposeAsyncNotifier<List<Account>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
