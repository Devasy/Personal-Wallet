import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/settings_provider.dart';
import '../core/providers/account_provider.dart';
import '../services/csv_import_service.dart';
import '../widgets/settings_section.dart';
import '../widgets/settings_tile.dart';
import '../widgets/csv_import_widget.dart';
import '../widgets/csv_export_widget.dart';
import '../models/currency.dart';
import 'sms_settings_screen.dart';
import 'animation_demo_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(settingsNotifierProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (settings) {
          // Get settings notifier for updates
          final settingsNotifier = ref.read(settingsNotifierProvider.notifier);

          return ListView(
            children: [
              // Import/Export Settings
              SettingsSection(
                title: 'Import & Export',
                children: [
                  SettingsTile(
                    leading: const Icon(Icons.file_upload),
                    title: 'Import CSV Data',
                    subtitle: 'Import transactions from CSV file',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showImportDialog(),
                  ),
                  SettingsTile(
                    leading: const Icon(Icons.file_download),
                    title: 'Export CSV Data',
                    subtitle: 'Export transactions to CSV file',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showExportDialog(),
                  ),
                  SettingsDropdownTile<String>(
                    leading: const Icon(Icons.view_list),
                    title: 'Default CSV Format',
                    subtitle: 'Preferred format for CSV operations',
                    value: settings.defaultCsvFormat,
                    items: CSVImportService.supportedFormats.map((format) {
                      return DropdownMenuItem(
                        value: format,
                        child: Text(format),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        settingsNotifier.updateSetting(
                          'defaultCsvFormat',
                          value,
                        );
                      }
                    },
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.auto_awesome),
                    title: 'Auto Import',
                    subtitle: 'Automatically import detected files',
                    value: settings.autoImportEnabled,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'autoImportEnabled',
                      value,
                    ),
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.notifications),
                    title: 'Import Notifications',
                    subtitle: 'Show notifications for import operations',
                    value: settings.importNotificationsEnabled,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'importNotificationsEnabled',
                      value,
                    ),
                  ),
                ],
              ),

              // SMS Integration Settings
              SettingsSection(
                title: 'SMS Integration',
                children: [
                  SettingsTile(
                    leading: const Icon(Icons.sms),
                    title: 'SMS Settings',
                    subtitle: 'Configure SMS parsing and banks',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _navigateToSmsSettings(),
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.message),
                    title: 'SMS Parsing',
                    subtitle: 'Parse bank SMS for transactions',
                    value: settings.smsParsingEnabled,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'smsParsingEnabled',
                      value,
                    ),
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.auto_fix_high),
                    title: 'Auto Create Transactions',
                    subtitle: 'Automatically create transactions from SMS',
                    value: settings.autoCreateTransactions,
                    enabled: settings.smsParsingEnabled,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'autoCreateTransactions',
                      value,
                    ),
                  ),
                  SettingsSliderTile(
                    leading: const Icon(Icons.timer),
                    title: 'SMS Check Frequency',
                    subtitle: 'How often to check for new SMS messages',
                    value: settings.smsCheckFrequencyMinutes.toDouble(),
                    min: 5,
                    max: 120,
                    divisions: 23,
                    enabled: settings.smsParsingEnabled,
                    valueFormatter: (value) => '${value.toInt()} min',
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'smsCheckFrequencyMinutes',
                      value.toInt(),
                    ),
                  ),
                ],
              ),

              // Display Settings
              SettingsSection(
                title: 'Display',
                children: [
                  SettingsDropdownTile<String>(
                    leading: const Icon(Icons.palette),
                    title: 'Theme',
                    subtitle: 'App appearance theme',
                    value: settings.themeMode,
                    items: const [
                      DropdownMenuItem(value: 'system', child: Text('System')),
                      DropdownMenuItem(value: 'light', child: Text('Light')),
                      DropdownMenuItem(value: 'dark', child: Text('Dark')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        settingsNotifier.setThemeMode(value);
                      }
                    },
                  ),
                  SettingsDropdownTile<String>(
                    leading: const Icon(Icons.attach_money),
                    title: 'Currency',
                    subtitle: 'Display currency and symbol',
                    value: settings.currencyCode,
                    items: SupportedCurrencies.all.map((currency) {
                      return DropdownMenuItem(
                        value: currency.code,
                        child: Text(
                          '${currency.code} (${currency.symbol}) - ${currency.name}',
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        final currency = SupportedCurrencies.findByCode(value);
                        if (currency != null) {
                          settingsNotifier.setCurrencyCode(value);
                          settingsNotifier.setCurrencySymbol(currency.symbol);
                        }
                      }
                    },
                  ),
                  SettingsDropdownTile<String>(
                    leading: const Icon(Icons.date_range),
                    title: 'Date Format',
                    subtitle: 'How dates are displayed',
                    value: settings.dateFormat,
                    items: const [
                      DropdownMenuItem(
                        value: 'dd/MM/yyyy',
                        child: Text('DD/MM/YYYY'),
                      ),
                      DropdownMenuItem(
                        value: 'MM/dd/yyyy',
                        child: Text('MM/DD/YYYY'),
                      ),
                      DropdownMenuItem(
                        value: 'yyyy-MM-dd',
                        child: Text('YYYY-MM-DD'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        settingsNotifier.setDateFormat(value);
                      }
                    },
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.access_time),
                    title: '24 Hour Format',
                    subtitle: 'Use 24-hour time format',
                    value: settings.use24HourFormat,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'use24HourFormat',
                      value,
                    ),
                  ),
                ],
              ),

              // Account Settings
              SettingsSection(
                title: 'Accounts',
                children: [
                  // Get accounts for dropdown
                  ...() {
                    final accountsAsync = ref.watch(accountNotifierProvider);
                    return accountsAsync.maybeWhen(
                      data: (accounts) => [
                        SettingsDropdownTile<String?>(
                          leading: const Icon(Icons.account_balance_wallet),
                          title: 'Default Account',
                          subtitle: 'Account for new transactions',
                          value: settings.defaultAccountId,
                          items: [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('None'),
                            ),
                            ...accounts.map((account) {
                              return DropdownMenuItem(
                                value: account.id,
                                child: Text(account.name),
                              );
                            }),
                          ],
                          onChanged: (value) => settingsNotifier.updateSetting(
                            'defaultAccountId',
                            value,
                          ),
                        ),
                      ],
                      orElse: () => [],
                    );
                  }(),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.visibility),
                    title: 'Show Account Balances',
                    subtitle: 'Display balances on account cards',
                    value: settings.showAccountBalances,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'showAccountBalances',
                      value,
                    ),
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.group),
                    title: 'Group Accounts by Type',
                    subtitle: 'Group accounts by their type',
                    value: settings.groupAccountsByType,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'groupAccountsByType',
                      value,
                    ),
                  ),
                ],
              ),

              // Notification Settings
              SettingsSection(
                title: 'Notifications',
                children: [
                  SettingsSwitchTile(
                    leading: const Icon(Icons.warning),
                    title: 'Low Balance Alerts',
                    subtitle: 'Notify when account balance is low',
                    value: settings.lowBalanceAlertsEnabled,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'lowBalanceAlertsEnabled',
                      value,
                    ),
                  ),
                  SettingsSliderTile(
                    leading: const Icon(Icons.money_off),
                    title: 'Low Balance Threshold',
                    subtitle: 'Balance level that triggers alert',
                    value: settings.lowBalanceThreshold,
                    min: 0,
                    max: 10000,
                    divisions: 100,
                    enabled: settings.lowBalanceAlertsEnabled,
                    valueFormatter: (value) =>
                        '${settings.currencySymbol}${value.toInt()}',
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'lowBalanceThreshold',
                      value,
                    ),
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.notification_important),
                    title: 'Transaction Alerts',
                    subtitle: 'Notify for new transactions',
                    value: settings.transactionAlertsEnabled,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'transactionAlertsEnabled',
                      value,
                    ),
                  ),
                ],
              ),

              // Developer Settings
              SettingsSection(
                title: 'Developer',
                children: [
                  SettingsTile(
                    leading: const Icon(Icons.animation),
                    title: 'Animation Demo',
                    subtitle: 'View enhanced animation examples',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showAnimationDemo(),
                  ),
                ],
              ),

              // Advanced Settings
              SettingsSection(
                title: 'Advanced',
                children: [
                  SettingsSwitchTile(
                    leading: const Icon(Icons.backup),
                    title: 'Enable Backups',
                    subtitle: 'Automatically backup data',
                    value: settings.enableBackups,
                    onChanged: (value) =>
                        settingsNotifier.updateSetting('enableBackups', value),
                  ),
                  SettingsDropdownTile<String>(
                    leading: const Icon(Icons.schedule),
                    title: 'Backup Frequency',
                    subtitle: 'How often to backup data',
                    value: settings.backupFrequency,
                    enabled: settings.enableBackups,
                    items: const [
                      DropdownMenuItem(value: 'daily', child: Text('Daily')),
                      DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                      DropdownMenuItem(
                        value: 'monthly',
                        child: Text('Monthly'),
                      ),
                      DropdownMenuItem(value: 'never', child: Text('Never')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        settingsNotifier.updateSetting(
                          'backupFrequency',
                          value,
                        );
                      }
                    },
                  ),
                  SettingsSliderTile(
                    leading: const Icon(Icons.list),
                    title: 'Transactions Per Page',
                    subtitle: 'Number of transactions to load at once',
                    value: settings.maxTransactionsPerPage.toDouble(),
                    min: 10,
                    max: 200,
                    divisions: 19,
                    valueFormatter: (value) => value.toInt().toString(),
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'maxTransactionsPerPage',
                      value.toInt(),
                    ),
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.analytics),
                    title: 'Enable Analytics',
                    subtitle: 'Collect usage analytics to improve app',
                    value: settings.enableAnalytics,
                    onChanged: (value) => settingsNotifier.updateSetting(
                      'enableAnalytics',
                      value,
                    ),
                  ),
                  SettingsSwitchTile(
                    leading: const Icon(Icons.bug_report),
                    title: 'Debug Mode',
                    subtitle: 'Enable debug logging and features',
                    value: settings.debugMode,
                    onChanged: (value) =>
                        settingsNotifier.updateSetting('debugMode', value),
                  ),
                ],
              ),

              // Reset Settings
              SettingsSection(
                title: 'Reset',
                children: [
                  SettingsTile(
                    leading: const Icon(Icons.restore, color: Colors.orange),
                    title: 'Reset Settings',
                    subtitle: 'Reset all settings to default values',
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showResetDialog(),
                  ),
                ],
              ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  void _showImportDialog() {
    showDialog(context: context, builder: (context) => const CSVImportWidget());
  }

  void _showExportDialog() {
    showDialog(context: context, builder: (context) => const CSVExportWidget());
  }

  void _showAnimationDemo() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AnimationDemoScreen()),
    );
  }

  void _navigateToSmsSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SmsSettingsScreen()),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Settings'),
        content: const Text(
          'Are you sure you want to reset all settings to their default values? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              final settingsNotifier = ref.read(
                settingsNotifierProvider.notifier,
              );
              await settingsNotifier.resetSettings();

              if (mounted) {
                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text('Settings reset successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
