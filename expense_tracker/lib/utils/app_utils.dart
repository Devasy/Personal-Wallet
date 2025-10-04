import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../services/currency_manager.dart';
import '../models/currency.dart';

class AppUtils {
  static final CurrencyManager _currencyManager = CurrencyManager();

  // Currency formatting using Currency Manager
  static String formatCurrency(
    double amount, {
    String? symbol,
    Currency? currency,
  }) {
    if (currency != null) {
      return _currencyManager.formatCurrency(amount, currency: currency);
    } else if (symbol != null) {
      return _currencyManager.formatCurrencyWithSymbol(amount, symbol);
    } else {
      return _currencyManager.formatCurrency(amount);
    }
  }

  // Format with account-specific currency
  static String formatAccountCurrency(
    double amount,
    String accountCurrencyCode,
  ) {
    return _currencyManager.formatAccountCurrency(amount, accountCurrencyCode);
  }

  // Legacy method for backward compatibility
  @Deprecated('Use formatCurrency() without parameters for default currency')
  static String formatCurrencyLegacy(double amount, {String symbol = '\$'}) {
    final formatter = NumberFormat.currency(symbol: symbol, decimalDigits: 2);
    return formatter.format(amount);
  }

  // Date formatting
  static String formatDate(DateTime date) {
    return DateFormat('MMM dd, yyyy').format(date);
  }

  static String formatDateShort(DateTime date) {
    return DateFormat('MMM dd').format(date);
  }

  static String formatTime(DateTime date) {
    return DateFormat('h:mm a').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('MMM dd, yyyy h:mm a').format(date);
  }

  // Color utilities
  static Color getAmountColor(double amount, bool isDebit) {
    if (amount == 0) return Colors.grey;
    return isDebit ? Colors.red : Colors.green;
  }

  static Color getNetWorthColor(double netWorth) {
    if (netWorth > 0) return Colors.green;
    if (netWorth < 0) return Colors.red;
    return Colors.grey;
  }

  // Icon utilities
  static IconData getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'local_grocery_store':
        return Icons.local_grocery_store;
      case 'restaurant':
        return Icons.restaurant;
      case 'fastfood':
        return Icons.fastfood;
      case 'local_cafe':
        return Icons.local_cafe;
      case 'local_gas_station':
        return Icons.local_gas_station;
      case 'train':
        return Icons.train;
      case 'local_taxi':
        return Icons.local_taxi;
      case 'local_parking':
        return Icons.local_parking;
      case 'build':
        return Icons.build;
      case 'flight':
        return Icons.flight;
      case 'hotel':
        return Icons.hotel;
      case 'attractions':
        return Icons.attractions;
      case 'security':
        return Icons.security;
      case 'face':
        return Icons.face;
      case 'checkroom':
        return Icons.checkroom;
      case 'home':
        return Icons.home;
      case 'electrical_services':
        return Icons.electrical_services;
      case 'home_repair_service':
        return Icons.home_repair_service;
      case 'account_balance':
        return Icons.account_balance;
      case 'trending_up':
        return Icons.trending_up;
      case 'movie':
        return Icons.movie;
      case 'medical_services':
        return Icons.medical_services;
      case 'school':
        return Icons.school;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'volunteer_activism':
        return Icons.volunteer_activism;
      case 'category':
        return Icons.category;
      case 'work':
        return Icons.work;
      case 'laptop':
        return Icons.laptop;
      case 'business':
        return Icons.business;
      case 'monetization_on':
        return Icons.monetization_on;
      default:
        return Icons.category;
    }
  }

  static IconData getAccountTypeIcon(String accountType) {
    switch (accountType) {
      case 'checking':
        return Icons.account_balance;
      case 'savings':
        return Icons.savings;
      case 'creditCard':
        return Icons.credit_card;
      case 'cash':
        return Icons.account_balance_wallet;
      case 'investment':
        return Icons.trending_up;
      case 'debt':
        return Icons.money_off;
      default:
        return Icons.account_balance_wallet;
    }
  }

  // Validation utilities
  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Amount is required';
    }

    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return 'Please enter a valid amount';
    }

    return null;
  }

  static String? validateDescription(String? value) {
    if (value == null || value.isEmpty) {
      return 'Description is required';
    }

    if (value.length > 100) {
      return 'Description must be less than 100 characters';
    }

    return null;
  }

  static String? validateAccountName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Account name is required';
    }

    if (value.length > 50) {
      return 'Account name must be less than 50 characters';
    }

    return null;
  }

  // Animation utilities
  static Duration get standardAnimationDuration =>
      const Duration(milliseconds: 300);
  static Duration get fastAnimationDuration =>
      const Duration(milliseconds: 150);
  static Duration get slowAnimationDuration =>
      const Duration(milliseconds: 500);

  static Curve get standardCurve => Curves.easeInOut;
  static Curve get bounceCurve => Curves.bounceOut;

  // Haptic feedback
  static void lightHaptic() {
    HapticFeedback.lightImpact();
  }

  static void mediumHaptic() {
    HapticFeedback.mediumImpact();
  }

  static void heavyHaptic() {
    HapticFeedback.heavyImpact();
  }

  static void selectionHaptic() {
    HapticFeedback.selectionClick();
  }

  // Screen size utilities
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width > 600;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width > 1200;
  }

  static int getGridColumns(BuildContext context) {
    if (isDesktop(context)) return 4;
    if (isTablet(context)) return 3;
    return 2;
  }

  // Error handling
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
