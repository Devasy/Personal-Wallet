import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../services/settings_service.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsService _settingsService = SettingsService();

  AppSettings _settings = const AppSettings();
  bool _isLoading = false;
  String? _error;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  SettingsProvider() {
    loadSettings();
  }

  /// Load settings from storage
  Future<void> loadSettings() async {
    _setLoading(true);
    _error = null;

    try {
      _settings = await _settingsService.loadSettings();
    } catch (e) {
      _error = 'Failed to load settings: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// Save current settings to storage
  Future<bool> saveSettings() async {
    _error = null;

    try {
      final success = await _settingsService.saveSettings(_settings);
      if (!success) {
        _error = 'Failed to save settings';
      }
      return success;
    } catch (e) {
      _error = 'Failed to save settings: $e';
      return false;
    }
  }

  /// Update settings and save
  Future<bool> updateSettings(AppSettings newSettings) async {
    _settings = newSettings;
    notifyListeners();
    return await saveSettings();
  }

  /// Reset settings to defaults
  Future<bool> resetSettings() async {
    _error = null;

    try {
      final success = await _settingsService.resetSettings();
      if (success) {
        _settings = const AppSettings();
        notifyListeners();
      } else {
        _error = 'Failed to reset settings';
      }
      return success;
    } catch (e) {
      _error = 'Failed to reset settings: $e';
      return false;
    }
  }

  /// Update a specific setting
  Future<bool> updateSetting<T>(String key, T value) async {
    _error = null;

    try {
      final success = await _settingsService.updateSetting(key, value);
      if (success) {
        // Reload settings to reflect the change
        await loadSettings();
      } else {
        _error = 'Failed to update setting: $key';
      }
      return success;
    } catch (e) {
      _error = 'Failed to update setting $key: $e';
      return false;
    }
  }

  // Convenience methods for specific settings
  Future<bool> setDefaultCsvFormat(String format) =>
      updateSetting('defaultCsvFormat', format);
  Future<bool> setAutoImportEnabled(bool enabled) =>
      updateSetting('autoImportEnabled', enabled);
  Future<bool> setSmsParsingEnabled(bool enabled) =>
      updateSetting('smsParsingEnabled', enabled);
  Future<bool> setAutoCreateTransactions(bool enabled) =>
      updateSetting('autoCreateTransactions', enabled);
  Future<bool> setThemeMode(String mode) => updateSetting('themeMode', mode);
  Future<bool> setCurrencyCode(String code) =>
      updateSetting('currencyCode', code);
  Future<bool> setCurrencySymbol(String symbol) =>
      updateSetting('currencySymbol', symbol);
  Future<bool> setDateFormat(String format) =>
      updateSetting('dateFormat', format);
  Future<bool> setDefaultAccount(String? accountId) =>
      updateSetting('defaultAccountId', accountId);

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
