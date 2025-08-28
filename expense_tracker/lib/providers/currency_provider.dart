import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/currency.dart';

class CurrencyProvider with ChangeNotifier {
  static const String _currencyKey = 'selected_currency';
  Currency _selectedCurrency = SupportedCurrencies.defaultCurrency;

  CurrencyProvider() {
    _loadCurrency();
  }

  Currency get selectedCurrency => _selectedCurrency;

  Future<void> _loadCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    final currencyCode = prefs.getString(_currencyKey);

    if (currencyCode != null) {
      final currency = SupportedCurrencies.findByCode(currencyCode);
      if (currency != null) {
        _selectedCurrency = currency;
      }
    }
    notifyListeners();
  }

  Future<void> updateCurrency(Currency newCurrency) async {
    if (_selectedCurrency == newCurrency) return;

    _selectedCurrency = newCurrency;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, newCurrency.code);
    notifyListeners();
  }
}
