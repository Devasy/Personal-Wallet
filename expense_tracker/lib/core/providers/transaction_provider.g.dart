// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$recentTransactionsHash() =>
    r'e066f703714ff3407ccd7081a9ce6649a0d3019b';

/// Provider for recent transactions (last 10)
///
/// This is a separate provider that automatically updates
/// when the main transaction list changes.
///
/// Copied from [recentTransactions].
@ProviderFor(recentTransactions)
final recentTransactionsProvider =
    AutoDisposeFutureProvider<List<Transaction>>.internal(
      recentTransactions,
      name: r'recentTransactionsProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$recentTransactionsHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef RecentTransactionsRef = AutoDisposeFutureProviderRef<List<Transaction>>;
String _$transactionsByAccountHash() =>
    r'30a0101b508ea207350cbe1c3e5c9fd9eb29142b';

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

/// Provider for transactions filtered by account
///
/// Usage:
/// ```dart
/// final accountTransactions = ref.watch(
///   transactionsByAccountProvider(accountId)
/// );
/// ```
///
/// Copied from [transactionsByAccount].
@ProviderFor(transactionsByAccount)
const transactionsByAccountProvider = TransactionsByAccountFamily();

/// Provider for transactions filtered by account
///
/// Usage:
/// ```dart
/// final accountTransactions = ref.watch(
///   transactionsByAccountProvider(accountId)
/// );
/// ```
///
/// Copied from [transactionsByAccount].
class TransactionsByAccountFamily
    extends Family<AsyncValue<List<Transaction>>> {
  /// Provider for transactions filtered by account
  ///
  /// Usage:
  /// ```dart
  /// final accountTransactions = ref.watch(
  ///   transactionsByAccountProvider(accountId)
  /// );
  /// ```
  ///
  /// Copied from [transactionsByAccount].
  const TransactionsByAccountFamily();

  /// Provider for transactions filtered by account
  ///
  /// Usage:
  /// ```dart
  /// final accountTransactions = ref.watch(
  ///   transactionsByAccountProvider(accountId)
  /// );
  /// ```
  ///
  /// Copied from [transactionsByAccount].
  TransactionsByAccountProvider call(String accountId) {
    return TransactionsByAccountProvider(accountId);
  }

  @override
  TransactionsByAccountProvider getProviderOverride(
    covariant TransactionsByAccountProvider provider,
  ) {
    return call(provider.accountId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'transactionsByAccountProvider';
}

/// Provider for transactions filtered by account
///
/// Usage:
/// ```dart
/// final accountTransactions = ref.watch(
///   transactionsByAccountProvider(accountId)
/// );
/// ```
///
/// Copied from [transactionsByAccount].
class TransactionsByAccountProvider
    extends AutoDisposeFutureProvider<List<Transaction>> {
  /// Provider for transactions filtered by account
  ///
  /// Usage:
  /// ```dart
  /// final accountTransactions = ref.watch(
  ///   transactionsByAccountProvider(accountId)
  /// );
  /// ```
  ///
  /// Copied from [transactionsByAccount].
  TransactionsByAccountProvider(String accountId)
    : this._internal(
        (ref) =>
            transactionsByAccount(ref as TransactionsByAccountRef, accountId),
        from: transactionsByAccountProvider,
        name: r'transactionsByAccountProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$transactionsByAccountHash,
        dependencies: TransactionsByAccountFamily._dependencies,
        allTransitiveDependencies:
            TransactionsByAccountFamily._allTransitiveDependencies,
        accountId: accountId,
      );

  TransactionsByAccountProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.accountId,
  }) : super.internal();

  final String accountId;

  @override
  Override overrideWith(
    FutureOr<List<Transaction>> Function(TransactionsByAccountRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TransactionsByAccountProvider._internal(
        (ref) => create(ref as TransactionsByAccountRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        accountId: accountId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Transaction>> createElement() {
    return _TransactionsByAccountProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionsByAccountProvider &&
        other.accountId == accountId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, accountId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TransactionsByAccountRef
    on AutoDisposeFutureProviderRef<List<Transaction>> {
  /// The parameter `accountId` of this provider.
  String get accountId;
}

class _TransactionsByAccountProviderElement
    extends AutoDisposeFutureProviderElement<List<Transaction>>
    with TransactionsByAccountRef {
  _TransactionsByAccountProviderElement(super.provider);

  @override
  String get accountId => (origin as TransactionsByAccountProvider).accountId;
}

String _$transactionsByCategoryHash() =>
    r'b77281f663f54e69f9897d6c83a0cf52f287c00c';

/// Provider for transactions filtered by category
///
/// Copied from [transactionsByCategory].
@ProviderFor(transactionsByCategory)
const transactionsByCategoryProvider = TransactionsByCategoryFamily();

/// Provider for transactions filtered by category
///
/// Copied from [transactionsByCategory].
class TransactionsByCategoryFamily
    extends Family<AsyncValue<List<Transaction>>> {
  /// Provider for transactions filtered by category
  ///
  /// Copied from [transactionsByCategory].
  const TransactionsByCategoryFamily();

  /// Provider for transactions filtered by category
  ///
  /// Copied from [transactionsByCategory].
  TransactionsByCategoryProvider call(String category) {
    return TransactionsByCategoryProvider(category);
  }

  @override
  TransactionsByCategoryProvider getProviderOverride(
    covariant TransactionsByCategoryProvider provider,
  ) {
    return call(provider.category);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'transactionsByCategoryProvider';
}

/// Provider for transactions filtered by category
///
/// Copied from [transactionsByCategory].
class TransactionsByCategoryProvider
    extends AutoDisposeFutureProvider<List<Transaction>> {
  /// Provider for transactions filtered by category
  ///
  /// Copied from [transactionsByCategory].
  TransactionsByCategoryProvider(String category)
    : this._internal(
        (ref) =>
            transactionsByCategory(ref as TransactionsByCategoryRef, category),
        from: transactionsByCategoryProvider,
        name: r'transactionsByCategoryProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$transactionsByCategoryHash,
        dependencies: TransactionsByCategoryFamily._dependencies,
        allTransitiveDependencies:
            TransactionsByCategoryFamily._allTransitiveDependencies,
        category: category,
      );

  TransactionsByCategoryProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.category,
  }) : super.internal();

  final String category;

  @override
  Override overrideWith(
    FutureOr<List<Transaction>> Function(TransactionsByCategoryRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TransactionsByCategoryProvider._internal(
        (ref) => create(ref as TransactionsByCategoryRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        category: category,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Transaction>> createElement() {
    return _TransactionsByCategoryProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionsByCategoryProvider &&
        other.category == category;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, category.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TransactionsByCategoryRef
    on AutoDisposeFutureProviderRef<List<Transaction>> {
  /// The parameter `category` of this provider.
  String get category;
}

class _TransactionsByCategoryProviderElement
    extends AutoDisposeFutureProviderElement<List<Transaction>>
    with TransactionsByCategoryRef {
  _TransactionsByCategoryProviderElement(super.provider);

  @override
  String get category => (origin as TransactionsByCategoryProvider).category;
}

String _$transactionsByDateRangeHash() =>
    r'b71fcfe46866366fa6f4644b9222ca42cc3df431';

/// Provider for transactions within a date range
///
/// Copied from [transactionsByDateRange].
@ProviderFor(transactionsByDateRange)
const transactionsByDateRangeProvider = TransactionsByDateRangeFamily();

/// Provider for transactions within a date range
///
/// Copied from [transactionsByDateRange].
class TransactionsByDateRangeFamily
    extends Family<AsyncValue<List<Transaction>>> {
  /// Provider for transactions within a date range
  ///
  /// Copied from [transactionsByDateRange].
  const TransactionsByDateRangeFamily();

  /// Provider for transactions within a date range
  ///
  /// Copied from [transactionsByDateRange].
  TransactionsByDateRangeProvider call({
    required DateTime startDate,
    required DateTime endDate,
  }) {
    return TransactionsByDateRangeProvider(
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  TransactionsByDateRangeProvider getProviderOverride(
    covariant TransactionsByDateRangeProvider provider,
  ) {
    return call(startDate: provider.startDate, endDate: provider.endDate);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'transactionsByDateRangeProvider';
}

/// Provider for transactions within a date range
///
/// Copied from [transactionsByDateRange].
class TransactionsByDateRangeProvider
    extends AutoDisposeFutureProvider<List<Transaction>> {
  /// Provider for transactions within a date range
  ///
  /// Copied from [transactionsByDateRange].
  TransactionsByDateRangeProvider({
    required DateTime startDate,
    required DateTime endDate,
  }) : this._internal(
         (ref) => transactionsByDateRange(
           ref as TransactionsByDateRangeRef,
           startDate: startDate,
           endDate: endDate,
         ),
         from: transactionsByDateRangeProvider,
         name: r'transactionsByDateRangeProvider',
         debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
             ? null
             : _$transactionsByDateRangeHash,
         dependencies: TransactionsByDateRangeFamily._dependencies,
         allTransitiveDependencies:
             TransactionsByDateRangeFamily._allTransitiveDependencies,
         startDate: startDate,
         endDate: endDate,
       );

  TransactionsByDateRangeProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.startDate,
    required this.endDate,
  }) : super.internal();

  final DateTime startDate;
  final DateTime endDate;

  @override
  Override overrideWith(
    FutureOr<List<Transaction>> Function(TransactionsByDateRangeRef provider)
    create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TransactionsByDateRangeProvider._internal(
        (ref) => create(ref as TransactionsByDateRangeRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        startDate: startDate,
        endDate: endDate,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<Transaction>> createElement() {
    return _TransactionsByDateRangeProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionsByDateRangeProvider &&
        other.startDate == startDate &&
        other.endDate == endDate;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, startDate.hashCode);
    hash = _SystemHash.combine(hash, endDate.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin TransactionsByDateRangeRef
    on AutoDisposeFutureProviderRef<List<Transaction>> {
  /// The parameter `startDate` of this provider.
  DateTime get startDate;

  /// The parameter `endDate` of this provider.
  DateTime get endDate;
}

class _TransactionsByDateRangeProviderElement
    extends AutoDisposeFutureProviderElement<List<Transaction>>
    with TransactionsByDateRangeRef {
  _TransactionsByDateRangeProviderElement(super.provider);

  @override
  DateTime get startDate =>
      (origin as TransactionsByDateRangeProvider).startDate;
  @override
  DateTime get endDate => (origin as TransactionsByDateRangeProvider).endDate;
}

String _$transactionNotifierHash() =>
    r'32d999867d8ba37ec98256606a1c3a9edce0910a';

/// Riverpod provider for managing transactions
///
/// This replaces the old ChangeNotifier-based TransactionProvider with
/// a modern Riverpod implementation that:
/// - Automatically handles loading/error states with AsyncValue
/// - Eliminates manual state management boilerplate
/// - Provides better performance and testability
/// - Supports automatic disposal and caching
///
/// Usage:
/// ```dart
/// // In a ConsumerWidget or Consumer
/// final transactions = ref.watch(transactionNotifierProvider);
///
/// transactions.when(
///   loading: () => LoadingIndicator(),
///   error: (e, st) => ErrorStateWidget(error: e),
///   data: (transactions) => ListView(...),
/// );
/// ```
///
/// Copied from [TransactionNotifier].
@ProviderFor(TransactionNotifier)
final transactionNotifierProvider =
    AutoDisposeAsyncNotifierProvider<
      TransactionNotifier,
      List<Transaction>
    >.internal(
      TransactionNotifier.new,
      name: r'transactionNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$transactionNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$TransactionNotifier = AutoDisposeAsyncNotifier<List<Transaction>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
