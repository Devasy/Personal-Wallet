// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'currency_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$defaultCurrencyHash() => r'49f4e09589fadcfc43feaf7e620243d710e27b44';

/// CurrencyNotifier - Riverpod Migration
///
/// Replaces old CurrencyProvider (165 lines with ChangeNotifier)
///
/// Key Improvements:
/// - Depends on SettingsNotifier for currency configuration
/// - No manual loading/error state management
/// - Automatic updates when settings change
/// - Type-safe with code generation
///
/// Usage:
/// ```dart
/// // Get default currency
/// final currency = ref.watch(defaultCurrencyProvider);
///
/// // Get currency manager
/// final manager = ref.watch(currencyManagerProvider);
///
/// // Get currency by code
/// final usd = ref.watch(currencyByCodeProvider('USD'));
/// ```
///
/// Copied from [defaultCurrency].
@ProviderFor(defaultCurrency)
final defaultCurrencyProvider = AutoDisposeProvider<Currency>.internal(
  defaultCurrency,
  name: r'defaultCurrencyProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$defaultCurrencyHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DefaultCurrencyRef = AutoDisposeProviderRef<Currency>;
String _$currencyManagerHash() => r'902b5f5d6c1b32541b420755eedd93640001ba8d';

/// See also [currencyManager].
@ProviderFor(currencyManager)
final currencyManagerProvider = AutoDisposeProvider<CurrencyManager>.internal(
  currencyManager,
  name: r'currencyManagerProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currencyManagerHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CurrencyManagerRef = AutoDisposeProviderRef<CurrencyManager>;
String _$currencyByCodeHash() => r'827e5ea7d4e9ad6a1b869d9183e47153389b6ca3';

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

/// See also [currencyByCode].
@ProviderFor(currencyByCode)
const currencyByCodeProvider = CurrencyByCodeFamily();

/// See also [currencyByCode].
class CurrencyByCodeFamily extends Family<Currency?> {
  /// See also [currencyByCode].
  const CurrencyByCodeFamily();

  /// See also [currencyByCode].
  CurrencyByCodeProvider call(String code) {
    return CurrencyByCodeProvider(code);
  }

  @override
  CurrencyByCodeProvider getProviderOverride(
    covariant CurrencyByCodeProvider provider,
  ) {
    return call(provider.code);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'currencyByCodeProvider';
}

/// See also [currencyByCode].
class CurrencyByCodeProvider extends AutoDisposeProvider<Currency?> {
  /// See also [currencyByCode].
  CurrencyByCodeProvider(String code)
    : this._internal(
        (ref) => currencyByCode(ref as CurrencyByCodeRef, code),
        from: currencyByCodeProvider,
        name: r'currencyByCodeProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$currencyByCodeHash,
        dependencies: CurrencyByCodeFamily._dependencies,
        allTransitiveDependencies:
            CurrencyByCodeFamily._allTransitiveDependencies,
        code: code,
      );

  CurrencyByCodeProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.code,
  }) : super.internal();

  final String code;

  @override
  Override overrideWith(Currency? Function(CurrencyByCodeRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: CurrencyByCodeProvider._internal(
        (ref) => create(ref as CurrencyByCodeRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        code: code,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<Currency?> createElement() {
    return _CurrencyByCodeProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CurrencyByCodeProvider && other.code == code;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, code.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin CurrencyByCodeRef on AutoDisposeProviderRef<Currency?> {
  /// The parameter `code` of this provider.
  String get code;
}

class _CurrencyByCodeProviderElement
    extends AutoDisposeProviderElement<Currency?>
    with CurrencyByCodeRef {
  _CurrencyByCodeProviderElement(super.provider);

  @override
  String get code => (origin as CurrencyByCodeProvider).code;
}

String _$supportedCurrenciesHash() =>
    r'6826a636d8d2ccbeca04556122ce24383c471217';

/// Provider for all supported currencies
///
/// Copied from [supportedCurrencies].
@ProviderFor(supportedCurrencies)
final supportedCurrenciesProvider =
    AutoDisposeProvider<List<Currency>>.internal(
      supportedCurrencies,
      name: r'supportedCurrenciesProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$supportedCurrenciesHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef SupportedCurrenciesRef = AutoDisposeProviderRef<List<Currency>>;
String _$convertCurrencyHash() => r'f3c612f123ea6fba4432cdc1555701593072a89e';

/// Provider to convert amount between currencies
///
/// Copied from [convertCurrency].
@ProviderFor(convertCurrency)
const convertCurrencyProvider = ConvertCurrencyFamily();

/// Provider to convert amount between currencies
///
/// Copied from [convertCurrency].
class ConvertCurrencyFamily extends Family<double> {
  /// Provider to convert amount between currencies
  ///
  /// Copied from [convertCurrency].
  const ConvertCurrencyFamily();

  /// Provider to convert amount between currencies
  ///
  /// Copied from [convertCurrency].
  ConvertCurrencyProvider call({
    required double amount,
    required String fromCode,
    required String toCode,
  }) {
    return ConvertCurrencyProvider(
      amount: amount,
      fromCode: fromCode,
      toCode: toCode,
    );
  }

  @override
  ConvertCurrencyProvider getProviderOverride(
    covariant ConvertCurrencyProvider provider,
  ) {
    return call(
      amount: provider.amount,
      fromCode: provider.fromCode,
      toCode: provider.toCode,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'convertCurrencyProvider';
}

/// Provider to convert amount between currencies
///
/// Copied from [convertCurrency].
class ConvertCurrencyProvider extends AutoDisposeProvider<double> {
  /// Provider to convert amount between currencies
  ///
  /// Copied from [convertCurrency].
  ConvertCurrencyProvider({
    required double amount,
    required String fromCode,
    required String toCode,
  }) : this._internal(
         (ref) => convertCurrency(
           ref as ConvertCurrencyRef,
           amount: amount,
           fromCode: fromCode,
           toCode: toCode,
         ),
         from: convertCurrencyProvider,
         name: r'convertCurrencyProvider',
         debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
             ? null
             : _$convertCurrencyHash,
         dependencies: ConvertCurrencyFamily._dependencies,
         allTransitiveDependencies:
             ConvertCurrencyFamily._allTransitiveDependencies,
         amount: amount,
         fromCode: fromCode,
         toCode: toCode,
       );

  ConvertCurrencyProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.amount,
    required this.fromCode,
    required this.toCode,
  }) : super.internal();

  final double amount;
  final String fromCode;
  final String toCode;

  @override
  Override overrideWith(double Function(ConvertCurrencyRef provider) create) {
    return ProviderOverride(
      origin: this,
      override: ConvertCurrencyProvider._internal(
        (ref) => create(ref as ConvertCurrencyRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        amount: amount,
        fromCode: fromCode,
        toCode: toCode,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<double> createElement() {
    return _ConvertCurrencyProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is ConvertCurrencyProvider &&
        other.amount == amount &&
        other.fromCode == fromCode &&
        other.toCode == toCode;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, amount.hashCode);
    hash = _SystemHash.combine(hash, fromCode.hashCode);
    hash = _SystemHash.combine(hash, toCode.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin ConvertCurrencyRef on AutoDisposeProviderRef<double> {
  /// The parameter `amount` of this provider.
  double get amount;

  /// The parameter `fromCode` of this provider.
  String get fromCode;

  /// The parameter `toCode` of this provider.
  String get toCode;
}

class _ConvertCurrencyProviderElement extends AutoDisposeProviderElement<double>
    with ConvertCurrencyRef {
  _ConvertCurrencyProviderElement(super.provider);

  @override
  double get amount => (origin as ConvertCurrencyProvider).amount;
  @override
  String get fromCode => (origin as ConvertCurrencyProvider).fromCode;
  @override
  String get toCode => (origin as ConvertCurrencyProvider).toCode;
}

String _$formatWithCurrencyHash() =>
    r'8f9882ffd6866bec2e9106547b3012f96b094676';

/// Provider to format amount with currency
///
/// Copied from [formatWithCurrency].
@ProviderFor(formatWithCurrency)
const formatWithCurrencyProvider = FormatWithCurrencyFamily();

/// Provider to format amount with currency
///
/// Copied from [formatWithCurrency].
class FormatWithCurrencyFamily extends Family<String> {
  /// Provider to format amount with currency
  ///
  /// Copied from [formatWithCurrency].
  const FormatWithCurrencyFamily();

  /// Provider to format amount with currency
  ///
  /// Copied from [formatWithCurrency].
  FormatWithCurrencyProvider call({
    required double amount,
    required String currencyCode,
  }) {
    return FormatWithCurrencyProvider(
      amount: amount,
      currencyCode: currencyCode,
    );
  }

  @override
  FormatWithCurrencyProvider getProviderOverride(
    covariant FormatWithCurrencyProvider provider,
  ) {
    return call(amount: provider.amount, currencyCode: provider.currencyCode);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'formatWithCurrencyProvider';
}

/// Provider to format amount with currency
///
/// Copied from [formatWithCurrency].
class FormatWithCurrencyProvider extends AutoDisposeProvider<String> {
  /// Provider to format amount with currency
  ///
  /// Copied from [formatWithCurrency].
  FormatWithCurrencyProvider({
    required double amount,
    required String currencyCode,
  }) : this._internal(
         (ref) => formatWithCurrency(
           ref as FormatWithCurrencyRef,
           amount: amount,
           currencyCode: currencyCode,
         ),
         from: formatWithCurrencyProvider,
         name: r'formatWithCurrencyProvider',
         debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
             ? null
             : _$formatWithCurrencyHash,
         dependencies: FormatWithCurrencyFamily._dependencies,
         allTransitiveDependencies:
             FormatWithCurrencyFamily._allTransitiveDependencies,
         amount: amount,
         currencyCode: currencyCode,
       );

  FormatWithCurrencyProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.amount,
    required this.currencyCode,
  }) : super.internal();

  final double amount;
  final String currencyCode;

  @override
  Override overrideWith(
    String Function(FormatWithCurrencyRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: FormatWithCurrencyProvider._internal(
        (ref) => create(ref as FormatWithCurrencyRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        amount: amount,
        currencyCode: currencyCode,
      ),
    );
  }

  @override
  AutoDisposeProviderElement<String> createElement() {
    return _FormatWithCurrencyProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is FormatWithCurrencyProvider &&
        other.amount == amount &&
        other.currencyCode == currencyCode;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, amount.hashCode);
    hash = _SystemHash.combine(hash, currencyCode.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin FormatWithCurrencyRef on AutoDisposeProviderRef<String> {
  /// The parameter `amount` of this provider.
  double get amount;

  /// The parameter `currencyCode` of this provider.
  String get currencyCode;
}

class _FormatWithCurrencyProviderElement
    extends AutoDisposeProviderElement<String>
    with FormatWithCurrencyRef {
  _FormatWithCurrencyProviderElement(super.provider);

  @override
  double get amount => (origin as FormatWithCurrencyProvider).amount;
  @override
  String get currencyCode =>
      (origin as FormatWithCurrencyProvider).currencyCode;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
