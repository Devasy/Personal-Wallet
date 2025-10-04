import 'package:intl/intl.dart';
import '../models/currency.dart';
import '../models/app_settings.dart';

class CurrencyManager {
  static final CurrencyManager _instance = CurrencyManager._internal();
  factory CurrencyManager() => _instance;
  CurrencyManager._internal();

  // Cache for app settings
  AppSettings? _appSettings;

  // Exchange rates (future implementation)
  final Map<String, double> _exchangeRates = {
    'USD': 1.0,
    'EUR': 0.85,
    'GBP': 0.73,
    'INR': 83.12,
    'JPY': 110.0,
    'CAD': 1.25,
    'AUD': 1.35,
    'CNY': 6.45,
    'CHF': 0.92,
    'SEK': 8.75,
  };

  /// Initialize the currency manager with app settings
  void initialize(AppSettings settings) {
    _appSettings = settings;
  }

  /// Get the default currency from app settings
  Currency getDefaultCurrency() {
    if (_appSettings == null) {
      return SupportedCurrencies.findByCode('INR') ??
          SupportedCurrencies.defaultCurrency;
    }

    return SupportedCurrencies.findByCode(_appSettings!.currencyCode) ??
        SupportedCurrencies.defaultCurrency;
  }

  /// Get currency by code
  Currency? getCurrencyByCode(String code) {
    return SupportedCurrencies.findByCode(code);
  }

  /// Get all supported currencies
  List<Currency> getSupportedCurrencies() {
    return SupportedCurrencies.all;
  }

  /// Format amount with default currency
  String formatCurrency(double amount, {Currency? currency}) {
    final curr = currency ?? getDefaultCurrency();
    return formatCurrencyWithSymbol(amount, curr.symbol);
  }

  /// Format amount with account-specific currency
  String formatAccountCurrency(double amount, String accountCurrencyCode) {
    final currency = getCurrencyByCode(accountCurrencyCode);
    if (currency != null) {
      return formatCurrencyWithSymbol(amount, currency.symbol);
    }
    // Fallback to default currency
    return formatCurrency(amount);
  }

  /// Format amount with specific symbol
  String formatCurrencyWithSymbol(double amount, String symbol) {
    final formatter = _getNumberFormat(symbol);
    return formatter.format(amount);
  }

  /// Convert amount from one currency to another
  double convertCurrency(double amount, String fromCode, String toCode) {
    if (fromCode == toCode) return amount;

    final fromRate = _exchangeRates[fromCode] ?? 1.0;
    final toRate = _exchangeRates[toCode] ?? 1.0;

    // Convert to USD first, then to target currency
    final usdAmount = amount / fromRate;
    return usdAmount * toRate;
  }

  /// Get exchange rate between two currencies
  double getExchangeRate(String fromCode, String toCode) {
    if (fromCode == toCode) return 1.0;

    final fromRate = _exchangeRates[fromCode] ?? 1.0;
    final toRate = _exchangeRates[toCode] ?? 1.0;

    return toRate / fromRate;
  }

  /// Update exchange rates (future API integration)
  void updateExchangeRates(Map<String, double> rates) {
    _exchangeRates.addAll(rates);
  }

  /// Get formatted currency with conversion info
  String formatWithConversion(double amount, String fromCode, String toCode) {
    final currency = getCurrencyByCode(toCode);
    if (currency == null || fromCode == toCode) {
      return formatCurrency(amount);
    }

    final convertedAmount = convertCurrency(amount, fromCode, toCode);
    final rate = getExchangeRate(fromCode, toCode);

    return '${formatCurrencyWithSymbol(convertedAmount, currency.symbol)} (${rate.toStringAsFixed(4)} $fromCode/$toCode)';
  }

  /// Check if currency is supported
  bool isCurrencySupported(String code) {
    return SupportedCurrencies.findByCode(code) != null;
  }

  /// Get currency symbol for code
  String getCurrencySymbol(String code) {
    final currency = getCurrencyByCode(code);
    return currency?.symbol ?? '\$';
  }

  /// Get currency name for code
  String getCurrencyName(String code) {
    final currency = getCurrencyByCode(code);
    return currency?.name ?? 'Unknown Currency';
  }

  /// Private helper to get number format
  NumberFormat _getNumberFormat(String symbol) {
    return NumberFormat.currency(symbol: symbol, decimalDigits: 2);
  }
}
