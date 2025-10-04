import 'package:flutter/material.dart';
import '../models/currency.dart';
import '../services/currency_manager.dart';
import 'settings_provider.dart';

class CurrencyProvider extends ChangeNotifier {
  final CurrencyManager _currencyManager = CurrencyManager();
  final SettingsProvider _settingsProvider;

  Currency? _defaultCurrency;
  bool _isLoading = false;
  String? _error;

  CurrencyProvider(this._settingsProvider) {
    _initializeCurrency();
    // Listen to settings changes
    _settingsProvider.addListener(_onSettingsChanged);
  }

  // Getters
  Currency get defaultCurrency =>
      _defaultCurrency ?? SupportedCurrencies.defaultCurrency;
  bool get isLoading => _isLoading;
  String? get error => _error;
  CurrencyManager get currencyManager => _currencyManager;

  /// Initialize currency from settings
  Future<void> _initializeCurrency() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _settingsProvider.loadSettings();
      _currencyManager.initialize(_settingsProvider.settings);
      _defaultCurrency = _currencyManager.getDefaultCurrency();
    } catch (e) {
      _error = 'Failed to initialize currency: $e';
      _defaultCurrency = SupportedCurrencies.defaultCurrency;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Handle settings changes
  void _onSettingsChanged() {
    final newSettings = _settingsProvider.settings;
    _currencyManager.initialize(newSettings);
    final newCurrency = _currencyManager.getDefaultCurrency();

    if (_defaultCurrency != newCurrency) {
      _defaultCurrency = newCurrency;
      notifyListeners();
    }
  }

  /// Change default currency
  Future<bool> changeDefaultCurrency(String currencyCode) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final currency = _currencyManager.getCurrencyByCode(currencyCode);
      if (currency == null) {
        throw Exception('Unsupported currency: $currencyCode');
      }

      // Update settings
      final success =
          await _settingsProvider.setCurrencyCode(currencyCode) &&
          await _settingsProvider.setCurrencySymbol(currency.symbol);

      if (success) {
        _defaultCurrency = currency;
        notifyListeners();
        return true;
      } else {
        throw Exception('Failed to update currency settings');
      }
    } catch (e) {
      _error = 'Failed to change currency: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get all supported currencies
  List<Currency> getSupportedCurrencies() {
    return _currencyManager.getSupportedCurrencies();
  }

  /// Get currency by code
  Currency? getCurrencyByCode(String code) {
    return _currencyManager.getCurrencyByCode(code);
  }

  /// Format amount with default currency
  String formatCurrency(double amount, {Currency? currency}) {
    return _currencyManager.formatCurrency(amount, currency: currency);
  }

  /// Format amount with account-specific currency
  String formatAccountCurrency(double amount, String accountCurrencyCode) {
    return _currencyManager.formatAccountCurrency(amount, accountCurrencyCode);
  }

  /// Convert currency
  double convertCurrency(double amount, String fromCode, String toCode) {
    return _currencyManager.convertCurrency(amount, fromCode, toCode);
  }

  /// Get exchange rate
  double getExchangeRate(String fromCode, String toCode) {
    return _currencyManager.getExchangeRate(fromCode, toCode);
  }

  /// Format with conversion info
  String formatWithConversion(double amount, String fromCode, String toCode) {
    return _currencyManager.formatWithConversion(amount, fromCode, toCode);
  }

  /// Check if currency is supported
  bool isCurrencySupported(String code) {
    return _currencyManager.isCurrencySupported(code);
  }

  /// Get currency symbol
  String getCurrencySymbol(String code) {
    return _currencyManager.getCurrencySymbol(code);
  }

  /// Get currency name
  String getCurrencyName(String code) {
    return _currencyManager.getCurrencyName(code);
  }

  /// Update exchange rates (for future API integration)
  void updateExchangeRates(Map<String, double> rates) {
    _currencyManager.updateExchangeRates(rates);
    notifyListeners();
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Refresh currency data
  Future<void> refresh() async {
    await _initializeCurrency();
  }

  @override
  void dispose() {
    _settingsProvider.removeListener(_onSettingsChanged);
    super.dispose();
  }
}
