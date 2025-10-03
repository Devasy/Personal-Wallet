import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/currency.dart';
import '../../services/currency_manager.dart';
import 'settings_provider.dart';

part 'currency_provider.g.dart';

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
@riverpod
Currency defaultCurrency(DefaultCurrencyRef ref) {
  final currencyCode = ref.watch(currencyCodeProvider);
  final manager = ref.watch(currencyManagerProvider);
  return manager.getCurrencyByCode(currencyCode) ?? SupportedCurrencies.defaultCurrency;
}

@riverpod
CurrencyManager currencyManager(CurrencyManagerRef ref) {
  final settings = ref.watch(settingsNotifierProvider).value;
  final manager = CurrencyManager();
  
  if (settings != null) {
    manager.initialize(settings);
  }
  
  return manager;
}

@riverpod
Currency? currencyByCode(CurrencyByCodeRef ref, String code) {
  final manager = ref.watch(currencyManagerProvider);
  return manager.getCurrencyByCode(code);
}

/// Provider for all supported currencies
@riverpod
List<Currency> supportedCurrencies(SupportedCurrenciesRef ref) {
  return SupportedCurrencies.all;
}

/// Provider to convert amount between currencies
@riverpod
double convertCurrency(
  ConvertCurrencyRef ref, {
  required double amount,
  required String fromCode,
  required String toCode,
}) {
  final manager = ref.watch(currencyManagerProvider);
  return manager.convertCurrency(amount, fromCode, toCode);
}

/// Provider to format amount with currency
@riverpod
String formatWithCurrency(
  FormatWithCurrencyRef ref, {
  required double amount,
  required String currencyCode,
}) {
  final manager = ref.watch(currencyManagerProvider);
  final currency = manager.getCurrencyByCode(currencyCode);
  
  if (currency == null) {
    return amount.toStringAsFixed(2);
  }
  
  return '${currency.symbol}${amount.toStringAsFixed(2)}';
}
