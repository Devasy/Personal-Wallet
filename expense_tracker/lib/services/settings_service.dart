import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_settings.dart';
import '../utils/logger.dart';

class SettingsService {
  static const String _settingsKey = 'app_settings';

  /// Load settings from SharedPreferences
  Future<AppSettings> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString(_settingsKey);

      if (settingsJson != null) {
        final Map<String, dynamic> settingsMap = jsonDecode(settingsJson);
        return AppSettings.fromJson(settingsMap);
      }
    } catch (e) {
      // If there's an error loading settings, return defaults
      AppLogger.error('Error loading settings: $e');
    }

    // Return default settings if none found or error occurred
    return const AppSettings();
  }

  /// Save settings to SharedPreferences
  Future<bool> saveSettings(AppSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = jsonEncode(settings.toJson());
      return await prefs.setString(_settingsKey, settingsJson);
    } catch (e) {
      AppLogger.error('Error saving settings: $e');
      return false;
    }
  }

  /// Reset settings to defaults
  Future<bool> resetSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_settingsKey);
    } catch (e) {
      AppLogger.error('Error resetting settings: $e');
      return false;
    }
  }

  /// Update a specific setting
  Future<bool> updateSetting<T>(String key, T value) async {
    try {
      final currentSettings = await loadSettings();

      // Create updated settings using copyWith based on the key
      AppSettings updatedSettings;

      switch (key) {
        case 'defaultCsvFormat':
          updatedSettings = currentSettings.copyWith(
            defaultCsvFormat: value as String,
          );
          break;
        case 'autoImportEnabled':
          updatedSettings = currentSettings.copyWith(
            autoImportEnabled: value as bool,
          );
          break;
        case 'importNotificationsEnabled':
          updatedSettings = currentSettings.copyWith(
            importNotificationsEnabled: value as bool,
          );
          break;
        case 'smsParsingEnabled':
          updatedSettings = currentSettings.copyWith(
            smsParsingEnabled: value as bool,
          );
          break;
        case 'autoCreateTransactions':
          updatedSettings = currentSettings.copyWith(
            autoCreateTransactions: value as bool,
          );
          break;
        case 'smsCheckFrequencyMinutes':
          updatedSettings = currentSettings.copyWith(
            smsCheckFrequencyMinutes: value as int,
          );
          break;
        case 'enabledBanks':
          updatedSettings = currentSettings.copyWith(
            enabledBanks: value as List<String>,
          );
          break;
        case 'currencySymbol':
          updatedSettings = currentSettings.copyWith(
            currencySymbol: value as String,
          );
          break;
        case 'currencyCode':
          updatedSettings = currentSettings.copyWith(
            currencyCode: value as String,
          );
          break;
        case 'dateFormat':
          updatedSettings = currentSettings.copyWith(
            dateFormat: value as String,
          );
          break;
        case 'use24HourFormat':
          updatedSettings = currentSettings.copyWith(
            use24HourFormat: value as bool,
          );
          break;
        case 'themeMode':
          updatedSettings = currentSettings.copyWith(
            themeMode: value as String,
          );
          break;
        case 'defaultAccountId':
          updatedSettings = currentSettings.copyWith(
            defaultAccountId: value as String?,
          );
          break;
        case 'showAccountBalances':
          updatedSettings = currentSettings.copyWith(
            showAccountBalances: value as bool,
          );
          break;
        case 'groupAccountsByType':
          updatedSettings = currentSettings.copyWith(
            groupAccountsByType: value as bool,
          );
          break;
        case 'lowBalanceAlertsEnabled':
          updatedSettings = currentSettings.copyWith(
            lowBalanceAlertsEnabled: value as bool,
          );
          break;
        case 'lowBalanceThreshold':
          updatedSettings = currentSettings.copyWith(
            lowBalanceThreshold: value as double,
          );
          break;
        case 'transactionAlertsEnabled':
          updatedSettings = currentSettings.copyWith(
            transactionAlertsEnabled: value as bool,
          );
          break;
        case 'exportNotificationsEnabled':
          updatedSettings = currentSettings.copyWith(
            exportNotificationsEnabled: value as bool,
          );
          break;
        case 'requireAppLock':
          updatedSettings = currentSettings.copyWith(
            requireAppLock: value as bool,
          );
          break;
        case 'enableBackups':
          updatedSettings = currentSettings.copyWith(
            enableBackups: value as bool,
          );
          break;
        case 'backupFrequency':
          updatedSettings = currentSettings.copyWith(
            backupFrequency: value as String,
          );
          break;
        case 'debugMode':
          updatedSettings = currentSettings.copyWith(debugMode: value as bool);
          break;
        case 'maxTransactionsPerPage':
          updatedSettings = currentSettings.copyWith(
            maxTransactionsPerPage: value as int,
          );
          break;
        case 'enableAnalytics':
          updatedSettings = currentSettings.copyWith(
            enableAnalytics: value as bool,
          );
          break;
        default:
          return false; // Unknown setting key
      }

      return await saveSettings(updatedSettings);
    } catch (e) {
      AppLogger.error('Error updating setting $key: $e');
      return false;
    }
  }
}
