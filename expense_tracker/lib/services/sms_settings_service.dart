import 'package:shared_preferences/shared_preferences.dart';
import '../models/bank_sms_pattern.dart';

class SmsSettingsService {
  static const String _smsParsingEnabledKey = 'sms_parsing_enabled';
  static const String _autoCreateTransactionsKey = 'auto_create_transactions';
  static const String _allowedSendersKey = 'allowed_senders';
  static const String _lastSmsProcessedKey = 'last_sms_processed';
  static const String _enabledBanksKey = 'enabled_banks';
  static const String _minAmountThresholdKey = 'min_amount_threshold';
  static const String _enableBackgroundProcessingKey =
      'enable_background_processing';

  /// Check if SMS parsing is enabled
  Future<bool> isSmsParsingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_smsParsingEnabledKey) ?? false;
  }

  /// Enable or disable SMS parsing
  Future<void> setSmsParsingEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_smsParsingEnabledKey, enabled);
  }

  /// Check if auto transaction creation is enabled
  Future<bool> isAutoCreateTransactionsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoCreateTransactionsKey) ?? false;
  }

  /// Enable or disable auto transaction creation
  Future<void> setAutoCreateTransactionsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoCreateTransactionsKey, enabled);
  }

  /// Get list of allowed SMS senders
  Future<List<String>> getAllowedSenders() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_allowedSendersKey) ?? [];
  }

  /// Set list of allowed SMS senders
  Future<void> setAllowedSenders(List<String> senders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_allowedSendersKey, senders);
  }

  /// Add sender to allowed list
  Future<void> addAllowedSender(String sender) async {
    final currentSenders = await getAllowedSenders();
    if (!currentSenders.contains(sender)) {
      currentSenders.add(sender);
      await setAllowedSenders(currentSenders);
    }
  }

  /// Remove sender from allowed list
  Future<void> removeAllowedSender(String sender) async {
    final currentSenders = await getAllowedSenders();
    currentSenders.remove(sender);
    await setAllowedSenders(currentSenders);
  }

  /// Get timestamp of last processed SMS
  Future<DateTime?> getLastSmsProcessedTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_lastSmsProcessedKey);
    return timestamp != null
        ? DateTime.fromMillisecondsSinceEpoch(timestamp)
        : null;
  }

  /// Set timestamp of last processed SMS
  Future<void> setLastSmsProcessedTime(DateTime timestamp) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastSmsProcessedKey, timestamp.millisecondsSinceEpoch);
  }

  /// Get list of enabled banks
  Future<List<BankType>> getEnabledBanks() async {
    final prefs = await SharedPreferences.getInstance();
    final bankStrings =
        prefs.getStringList(_enabledBanksKey) ??
        BankType.values.map((b) => b.toString()).toList();

    return bankStrings
        .map(
          (str) => BankType.values.firstWhere(
            (b) => b.toString() == str,
            orElse: () => BankType.other,
          ),
        )
        .toList();
  }

  /// Set list of enabled banks
  Future<void> setEnabledBanks(List<BankType> banks) async {
    final prefs = await SharedPreferences.getInstance();
    final bankStrings = banks.map((b) => b.toString()).toList();
    await prefs.setStringList(_enabledBanksKey, bankStrings);
  }

  /// Enable or disable a specific bank
  Future<void> setBankEnabled(BankType bank, bool enabled) async {
    final currentBanks = await getEnabledBanks();

    if (enabled && !currentBanks.contains(bank)) {
      currentBanks.add(bank);
    } else if (!enabled) {
      currentBanks.remove(bank);
    }

    await setEnabledBanks(currentBanks);
  }

  /// Check if a specific bank is enabled
  Future<bool> isBankEnabled(BankType bank) async {
    final enabledBanks = await getEnabledBanks();
    return enabledBanks.contains(bank);
  }

  /// Get minimum amount threshold for processing transactions
  Future<double> getMinAmountThreshold() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_minAmountThresholdKey) ?? 1.0;
  }

  /// Set minimum amount threshold for processing transactions
  Future<void> setMinAmountThreshold(double amount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_minAmountThresholdKey, amount);
  }

  /// Check if background processing is enabled
  Future<bool> isBackgroundProcessingEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_enableBackgroundProcessingKey) ?? false;
  }

  /// Enable or disable background processing
  Future<void> setBackgroundProcessingEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enableBackgroundProcessingKey, enabled);
  }

  /// Get all SMS settings as a map
  Future<Map<String, dynamic>> getAllSettings() async {
    final enabledBanks = await getEnabledBanks();
    return {
      'smsParsingEnabled': await isSmsParsingEnabled(),
      'autoCreateTransactions': await isAutoCreateTransactionsEnabled(),
      'allowedSenders': await getAllowedSenders(),
      'lastSmsProcessed': await getLastSmsProcessedTime(),
      'enabledBanks': enabledBanks.map((b) => b.toString()).toList(),
      'minAmountThreshold': await getMinAmountThreshold(),
      'backgroundProcessingEnabled': await isBackgroundProcessingEnabled(),
    };
  }

  /// Reset all SMS settings to defaults
  Future<void> resetToDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_smsParsingEnabledKey);
    await prefs.remove(_autoCreateTransactionsKey);
    await prefs.remove(_allowedSendersKey);
    await prefs.remove(_lastSmsProcessedKey);
    await prefs.remove(_enabledBanksKey);
    await prefs.remove(_minAmountThresholdKey);
    await prefs.remove(_enableBackgroundProcessingKey);
  }

  /// Export settings to JSON
  Future<Map<String, dynamic>> exportSettings() async {
    final settings = await getAllSettings();
    return {
      ...settings,
      'exportedAt': DateTime.now().toIso8601String(),
      'version': '1.0',
    };
  }

  /// Import settings from JSON
  Future<void> importSettings(Map<String, dynamic> settings) async {
    if (settings.containsKey('smsParsingEnabled')) {
      await setSmsParsingEnabled(settings['smsParsingEnabled'] as bool);
    }

    if (settings.containsKey('autoCreateTransactions')) {
      await setAutoCreateTransactionsEnabled(
        settings['autoCreateTransactions'] as bool,
      );
    }

    if (settings.containsKey('allowedSenders')) {
      await setAllowedSenders(
        List<String>.from(settings['allowedSenders'] as List),
      );
    }

    if (settings.containsKey('enabledBanks')) {
      final bankStrings = List<String>.from(settings['enabledBanks'] as List);
      final banks = bankStrings
          .map(
            (str) => BankType.values.firstWhere(
              (b) => b.toString() == str,
              orElse: () => BankType.other,
            ),
          )
          .toList();
      await setEnabledBanks(banks);
    }

    if (settings.containsKey('minAmountThreshold')) {
      await setMinAmountThreshold(settings['minAmountThreshold'] as double);
    }

    if (settings.containsKey('backgroundProcessingEnabled')) {
      await setBackgroundProcessingEnabled(
        settings['backgroundProcessingEnabled'] as bool,
      );
    }
  }
}
