class AppSettings {
  // Import/Export Settings
  final String defaultCsvFormat;
  final bool autoImportEnabled;
  final bool importNotificationsEnabled;

  // SMS Integration Settings
  final bool smsParsingEnabled;
  final bool autoCreateTransactions;
  final int smsCheckFrequencyMinutes;
  final List<String> enabledBanks;

  // Display Settings
  final String currencySymbol;
  final String currencyCode;
  final String dateFormat;
  final bool use24HourFormat;
  final String themeMode; // 'system', 'light', 'dark'

  // Account Settings
  final String? defaultAccountId;
  final bool showAccountBalances;
  final bool groupAccountsByType;

  // Notification Settings
  final bool lowBalanceAlertsEnabled;
  final double lowBalanceThreshold;
  final bool transactionAlertsEnabled;
  final bool exportNotificationsEnabled;

  // Security Settings
  final bool requireAppLock;
  final bool enableBackups;
  final String backupFrequency; // 'daily', 'weekly', 'monthly', 'never'

  // Advanced Settings
  final bool debugMode;
  final int maxTransactionsPerPage;
  final bool enableAnalytics;

  const AppSettings({
    // Import/Export defaults
    this.defaultCsvFormat = 'Personal Wallet Format',
    this.autoImportEnabled = false,
    this.importNotificationsEnabled = true,

    // SMS defaults
    this.smsParsingEnabled = true,
    this.autoCreateTransactions = false,
    this.smsCheckFrequencyMinutes = 30,
    this.enabledBanks = const ['HDFC', 'ICICI', 'SBI', 'Axis', 'Kotak'],

    // Display defaults
    this.currencySymbol = '₹',
    this.currencyCode = 'INR',
    this.dateFormat = 'dd/MM/yyyy',
    this.use24HourFormat = true,
    this.themeMode = 'system',

    // Account defaults
    this.defaultAccountId,
    this.showAccountBalances = true,
    this.groupAccountsByType = false,

    // Notification defaults
    this.lowBalanceAlertsEnabled = false,
    this.lowBalanceThreshold = 1000.0,
    this.transactionAlertsEnabled = false,
    this.exportNotificationsEnabled = true,

    // Security defaults
    this.requireAppLock = false,
    this.enableBackups = true,
    this.backupFrequency = 'weekly',

    // Advanced defaults
    this.debugMode = false,
    this.maxTransactionsPerPage = 50,
    this.enableAnalytics = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'defaultCsvFormat': defaultCsvFormat,
      'autoImportEnabled': autoImportEnabled,
      'importNotificationsEnabled': importNotificationsEnabled,
      'smsParsingEnabled': smsParsingEnabled,
      'autoCreateTransactions': autoCreateTransactions,
      'smsCheckFrequencyMinutes': smsCheckFrequencyMinutes,
      'enabledBanks': enabledBanks,
      'currencySymbol': currencySymbol,
      'currencyCode': currencyCode,
      'dateFormat': dateFormat,
      'use24HourFormat': use24HourFormat,
      'themeMode': themeMode,
      'defaultAccountId': defaultAccountId,
      'showAccountBalances': showAccountBalances,
      'groupAccountsByType': groupAccountsByType,
      'lowBalanceAlertsEnabled': lowBalanceAlertsEnabled,
      'lowBalanceThreshold': lowBalanceThreshold,
      'transactionAlertsEnabled': transactionAlertsEnabled,
      'exportNotificationsEnabled': exportNotificationsEnabled,
      'requireAppLock': requireAppLock,
      'enableBackups': enableBackups,
      'backupFrequency': backupFrequency,
      'debugMode': debugMode,
      'maxTransactionsPerPage': maxTransactionsPerPage,
      'enableAnalytics': enableAnalytics,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      defaultCsvFormat: json['defaultCsvFormat'] ?? 'Personal Wallet Format',
      autoImportEnabled: json['autoImportEnabled'] ?? false,
      importNotificationsEnabled: json['importNotificationsEnabled'] ?? true,
      smsParsingEnabled: json['smsParsingEnabled'] ?? true,
      autoCreateTransactions: json['autoCreateTransactions'] ?? false,
      smsCheckFrequencyMinutes: json['smsCheckFrequencyMinutes'] ?? 30,
      enabledBanks: List<String>.from(
        json['enabledBanks'] ?? ['HDFC', 'ICICI', 'SBI', 'Axis', 'Kotak'],
      ),
      currencySymbol: json['currencySymbol'] ?? '₹',
      currencyCode: json['currencyCode'] ?? 'INR',
      dateFormat: json['dateFormat'] ?? 'dd/MM/yyyy',
      use24HourFormat: json['use24HourFormat'] ?? true,
      themeMode: json['themeMode'] ?? 'system',
      defaultAccountId: json['defaultAccountId'],
      showAccountBalances: json['showAccountBalances'] ?? true,
      groupAccountsByType: json['groupAccountsByType'] ?? false,
      lowBalanceAlertsEnabled: json['lowBalanceAlertsEnabled'] ?? false,
      lowBalanceThreshold: json['lowBalanceThreshold']?.toDouble() ?? 1000.0,
      transactionAlertsEnabled: json['transactionAlertsEnabled'] ?? false,
      exportNotificationsEnabled: json['exportNotificationsEnabled'] ?? true,
      requireAppLock: json['requireAppLock'] ?? false,
      enableBackups: json['enableBackups'] ?? true,
      backupFrequency: json['backupFrequency'] ?? 'weekly',
      debugMode: json['debugMode'] ?? false,
      maxTransactionsPerPage: json['maxTransactionsPerPage'] ?? 50,
      enableAnalytics: json['enableAnalytics'] ?? true,
    );
  }

  AppSettings copyWith({
    String? defaultCsvFormat,
    bool? autoImportEnabled,
    bool? importNotificationsEnabled,
    bool? smsParsingEnabled,
    bool? autoCreateTransactions,
    int? smsCheckFrequencyMinutes,
    List<String>? enabledBanks,
    String? currencySymbol,
    String? currencyCode,
    String? dateFormat,
    bool? use24HourFormat,
    String? themeMode,
    String? defaultAccountId,
    bool? showAccountBalances,
    bool? groupAccountsByType,
    bool? lowBalanceAlertsEnabled,
    double? lowBalanceThreshold,
    bool? transactionAlertsEnabled,
    bool? exportNotificationsEnabled,
    bool? requireAppLock,
    bool? enableBackups,
    String? backupFrequency,
    bool? debugMode,
    int? maxTransactionsPerPage,
    bool? enableAnalytics,
  }) {
    return AppSettings(
      defaultCsvFormat: defaultCsvFormat ?? this.defaultCsvFormat,
      autoImportEnabled: autoImportEnabled ?? this.autoImportEnabled,
      importNotificationsEnabled:
          importNotificationsEnabled ?? this.importNotificationsEnabled,
      smsParsingEnabled: smsParsingEnabled ?? this.smsParsingEnabled,
      autoCreateTransactions:
          autoCreateTransactions ?? this.autoCreateTransactions,
      smsCheckFrequencyMinutes:
          smsCheckFrequencyMinutes ?? this.smsCheckFrequencyMinutes,
      enabledBanks: enabledBanks ?? this.enabledBanks,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      currencyCode: currencyCode ?? this.currencyCode,
      dateFormat: dateFormat ?? this.dateFormat,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      themeMode: themeMode ?? this.themeMode,
      defaultAccountId: defaultAccountId ?? this.defaultAccountId,
      showAccountBalances: showAccountBalances ?? this.showAccountBalances,
      groupAccountsByType: groupAccountsByType ?? this.groupAccountsByType,
      lowBalanceAlertsEnabled:
          lowBalanceAlertsEnabled ?? this.lowBalanceAlertsEnabled,
      lowBalanceThreshold: lowBalanceThreshold ?? this.lowBalanceThreshold,
      transactionAlertsEnabled:
          transactionAlertsEnabled ?? this.transactionAlertsEnabled,
      exportNotificationsEnabled:
          exportNotificationsEnabled ?? this.exportNotificationsEnabled,
      requireAppLock: requireAppLock ?? this.requireAppLock,
      enableBackups: enableBackups ?? this.enableBackups,
      backupFrequency: backupFrequency ?? this.backupFrequency,
      debugMode: debugMode ?? this.debugMode,
      maxTransactionsPerPage:
          maxTransactionsPerPage ?? this.maxTransactionsPerPage,
      enableAnalytics: enableAnalytics ?? this.enableAnalytics,
    );
  }
}
