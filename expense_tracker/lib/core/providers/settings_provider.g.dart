// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$currencyCodeHash() => r'0c7411835d442752d768acb90138a7628063e40c';

/// Provider for currency code
///
/// Copied from [currencyCode].
@ProviderFor(currencyCode)
final currencyCodeProvider = AutoDisposeProvider<String>.internal(
  currencyCode,
  name: r'currencyCodeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currencyCodeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CurrencyCodeRef = AutoDisposeProviderRef<String>;
String _$currencySymbolHash() => r'fe5f70988c4ab957054f43eba5247b6be4487218';

/// Provider for currency symbol
///
/// Copied from [currencySymbol].
@ProviderFor(currencySymbol)
final currencySymbolProvider = AutoDisposeProvider<String>.internal(
  currencySymbol,
  name: r'currencySymbolProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$currencySymbolHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef CurrencySymbolRef = AutoDisposeProviderRef<String>;
String _$themeModeHash() => r'c2ba4e9e1afc4da9d80520b727bf08a7df38c455';

/// Provider for theme mode
///
/// Copied from [themeMode].
@ProviderFor(themeMode)
final themeModeProvider = AutoDisposeProvider<String>.internal(
  themeMode,
  name: r'themeModeProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$themeModeHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ThemeModeRef = AutoDisposeProviderRef<String>;
String _$dateFormatHash() => r'd57dc961ce856de6e765368eb3afba035728be55';

/// Provider for date format
///
/// Copied from [dateFormat].
@ProviderFor(dateFormat)
final dateFormatProvider = AutoDisposeProvider<String>.internal(
  dateFormat,
  name: r'dateFormatProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dateFormatHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef DateFormatRef = AutoDisposeProviderRef<String>;
String _$settingsNotifierHash() => r'94dfc4357c9d994bffc4f3e3cd3d47954f0c315f';

/// SettingsNotifier - Riverpod Migration
///
/// Replaces old SettingsProvider (119 lines with ChangeNotifier)
///
/// Key Improvements:
/// - AsyncNotifier pattern for automatic state management
/// - No manual loading/error state variables
/// - AsyncValue.guard() for automatic error handling
/// - Type-safe with code generation
/// - Immutable state updates
///
/// Usage:
/// ```dart
/// // Watch settings
/// final settingsAsync = ref.watch(settingsNotifierProvider);
///
/// // Update settings
/// await ref.read(settingsNotifierProvider.notifier)
///     .updateSettings(newSettings);
///
/// // Reset settings
/// await ref.read(settingsNotifierProvider.notifier).resetSettings();
///
/// // Refresh
/// ref.invalidate(settingsNotifierProvider);
/// ```
///
/// Copied from [SettingsNotifier].
@ProviderFor(SettingsNotifier)
final settingsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<SettingsNotifier, AppSettings>.internal(
      SettingsNotifier.new,
      name: r'settingsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$settingsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$SettingsNotifier = AutoDisposeAsyncNotifier<AppSettings>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
