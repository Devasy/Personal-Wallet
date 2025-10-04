import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/app_settings.dart';
import '../../services/settings_service.dart';

part 'settings_provider.g.dart';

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
@riverpod
class SettingsNotifier extends _$SettingsNotifier {
  final SettingsService _settingsService = SettingsService();

  @override
  FutureOr<AppSettings> build() async {
    return await _loadSettings();
  }

  Future<AppSettings> _loadSettings() async {
    return await _settingsService.loadSettings();
  }

  /// Update settings and save
  Future<void> updateSettings(AppSettings newSettings) async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final success = await _settingsService.saveSettings(newSettings);
      if (!success) {
        throw Exception('Failed to save settings');
      }
      return newSettings;
    });
  }

  /// Reset settings to defaults
  Future<void> resetSettings() async {
    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      final success = await _settingsService.resetSettings();
      if (!success) {
        throw Exception('Failed to reset settings');
      }
      return const AppSettings();
    });
  }

  /// Update a specific setting by key
  Future<void> updateSetting<T>(String key, T value) async {
    final currentSettings = state.value;
    if (currentSettings == null) {
      throw Exception('Settings not loaded');
    }

    state = const AsyncValue.loading();

    state = await AsyncValue.guard(() async {
      // Create updated settings based on the key
      AppSettings updatedSettings = currentSettings;

      // Update the specific setting
      switch (key) {
        case 'currencyCode':
          updatedSettings = currentSettings.copyWith(
            currencyCode: value as String,
          );
          break;
        case 'currencySymbol':
          updatedSettings = currentSettings.copyWith(
            currencySymbol: value as String,
          );
          break;
        case 'themeMode':
          updatedSettings = currentSettings.copyWith(
            themeMode: value as String,
          );
          break;
        case 'dateFormat':
          updatedSettings = currentSettings.copyWith(
            dateFormat: value as String,
          );
          break;
        default:
          throw Exception('Unknown setting key: $key');
      }

      final success = await _settingsService.saveSettings(updatedSettings);
      if (!success) {
        throw Exception('Failed to save setting');
      }

      return updatedSettings;
    });
  }

  /// Update currency code
  Future<void> setCurrencyCode(String currencyCode) async {
    await updateSetting('currencyCode', currencyCode);
  }

  /// Update currency symbol
  Future<void> setCurrencySymbol(String currencySymbol) async {
    await updateSetting('currencySymbol', currencySymbol);
  }

  /// Update theme mode
  Future<void> setThemeMode(String themeMode) async {
    await updateSetting('themeMode', themeMode);
  }

  /// Update date format
  Future<void> setDateFormat(String dateFormat) async {
    await updateSetting('dateFormat', dateFormat);
  }
}

/// Provider for currency code
@riverpod
String currencyCode(CurrencyCodeRef ref) {
  final settingsAsync = ref.watch(settingsNotifierProvider);
  return settingsAsync.when(
    data: (settings) => settings.currencyCode,
    loading: () => 'USD',
    error: (_, __) => 'USD',
  );
}

/// Provider for currency symbol
@riverpod
String currencySymbol(CurrencySymbolRef ref) {
  final settingsAsync = ref.watch(settingsNotifierProvider);
  return settingsAsync.when(
    data: (settings) => settings.currencySymbol,
    loading: () => '\$',
    error: (_, __) => '\$',
  );
}

/// Provider for theme mode
@riverpod
String themeMode(ThemeModeRef ref) {
  final settingsAsync = ref.watch(settingsNotifierProvider);
  return settingsAsync.when(
    data: (settings) => settings.themeMode,
    loading: () => 'system',
    error: (_, __) => 'system',
  );
}

/// Provider for date format
@riverpod
String dateFormat(DateFormatRef ref) {
  final settingsAsync = ref.watch(settingsNotifierProvider);
  return settingsAsync.when(
    data: (settings) => settings.dateFormat,
    loading: () => 'yyyy-MM-dd',
    error: (_, __) => 'yyyy-MM-dd',
  );
}
