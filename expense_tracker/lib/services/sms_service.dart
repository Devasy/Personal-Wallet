import '../models/sms_message.dart' as app_models;
import '../utils/logger.dart';
import '../models/parsed_transaction.dart';
import '../models/transaction.dart';
import '../models/bank_sms_pattern.dart';
import 'sms_permission_service.dart';
import 'sms_parser_service.dart';
import 'sms_settings_service.dart';

// SMS Reader Service Implementation
import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';

class SmsService {
  final SmsPermissionService _permissionService = SmsPermissionService();
  final SmsParserService _parserService = SmsParserService();
  final SmsSettingsService _settingsService = SmsSettingsService();
  final SmsQuery _query = SmsQuery();

  /// Initialize SMS service - check permissions and settings
  Future<Map<String, dynamic>> initialize() async {
    final hasPermission = await _permissionService.hasPermission();
    final settingsEnabled = await _settingsService.isSmsParsingEnabled();
    final isSupported = await _isSmsReadingSupported();

    return {
      'hasPermission': hasPermission,
      'settingsEnabled': settingsEnabled,
      'isSupported': isSupported,
      'isReady': hasPermission && settingsEnabled && isSupported,
    };
  }

  /// Request SMS permissions
  Future<bool> requestPermissions() async {
    return await _permissionService.requestPermission();
  }

  /// Get SMS permission status
  Future<Map<String, dynamic>> getPermissionStatus() async {
    return await _permissionService.getPermissionStatus();
  }

  /// Process new SMS messages and extract transactions
  Future<List<ParsedTransaction>> processNewSmsMessages() async {
    final isReady = await _isServiceReady();
    if (!isReady) {
      return [];
    }

    try {
      // Get last processed time
      final lastProcessed = await _settingsService.getLastSmsProcessedTime();
      final now = DateTime.now();

      // Read new SMS messages
      final messages = await _readNewMessages(lastProcessed);

      // Parse transactions from SMS
      final parsedTransactions = _parserService.parseSmsMessages(messages);

      // Filter based on settings
      final filteredTransactions = await _filterTransactions(
        parsedTransactions,
      );

      // Update last processed time
      await _settingsService.setLastSmsProcessedTime(now);

      return filteredTransactions;
    } catch (e) {
      return [];
    }
  }

  /// Process ALL SMS messages (including historical ones) and extract transactions
  Future<List<ParsedTransaction>> processAllSmsMessages({
    int? limit,
    int? daysBack,
  }) async {
    final isReady = await _isServiceReady();
    if (!isReady) {
      return [];
    }

    try {
      // Read all SMS messages (or filtered by parameters)
      final messages = await _getRecentBankSms(
        limit: limit,
        daysBack: daysBack,
      );

      // Parse transactions from SMS
      final parsedTransactions = _parserService.parseSmsMessages(messages);

      // Filter based on settings
      final filteredTransactions = await _filterTransactions(
        parsedTransactions,
      );

      // Update last processed time to now (since we've processed everything)
      await _settingsService.setLastSmsProcessedTime(DateTime.now());

      return filteredTransactions;
    } catch (e) {
      return [];
    }
  }

  /// Process new SMS messages and auto-create transactions if enabled
  Future<int> processNewSmsAndAutoCreate(
    Function(Transaction) addTransaction,
  ) async {
    final isReady = await _isServiceReady();
    if (!isReady) {
      return 0;
    }

    // Check if auto-creation is enabled
    final isAutoCreateEnabled = await _settingsService
        .isAutoCreateTransactionsEnabled();
    if (!isAutoCreateEnabled) {
      return 0;
    }

    try {
      // Get parsed transactions
      final parsedTransactions = await processNewSmsMessages();

      if (parsedTransactions.isEmpty) {
        return 0;
      }

      // Get default account for auto-created transactions
      // For now, we'll need the first available account
      // This could be enhanced to allow user to select default account
      int transactionsCreated = 0;

      for (final parsed in parsedTransactions) {
        try {
          // Convert to Transaction and add
          final transaction = convertToTransaction(parsed, 'default');
          await addTransaction(transaction);
          transactionsCreated++;
        } catch (e) {
          // Continue with other transactions if one fails
          continue;
        }
      }

      return transactionsCreated;
    } catch (e) {
      return 0;
    }
  }

  /// Get recent bank SMS messages for review
  Future<List<app_models.SmsMessage>> getRecentBankSms({
    int? limit,
    int? daysBack,
  }) async {
    final isReady = await _isServiceReady();
    if (!isReady) {
      return [];
    }

    return await _getRecentBankSms(limit: limit, daysBack: daysBack);
  }

  /// Parse specific SMS messages for testing/review
  List<ParsedTransaction> parseMessages(List<app_models.SmsMessage> messages) {
    return _parserService.parseSmsMessages(messages);
  }

  /// Convert parsed transaction to app transaction
  Transaction convertToTransaction(
    ParsedTransaction parsed,
    String defaultAccountId,
  ) {
    return Transaction(
      id: _generateTransactionId(),
      accountId:
          defaultAccountId, // Use default or try to map from account number
      description: _generateDescription(parsed),
      amount: parsed.amount ?? 0.0,
      originalCurrency: parsed.currency ?? 'INR',
      convertedAmount: parsed.amount ?? 0.0,
      category: _categorizeTransaction(parsed),
      forWhom: null, // Could be enhanced to extract from merchant
      isDebit: _isDebitTransaction(parsed),
      timestamp: parsed.transactionDate ?? parsed.smsTimestamp,
      notes: _generateNotes(parsed),
      receiptPath: null,
    );
  }

  /// Get parsing statistics for debugging
  Future<Map<String, dynamic>> getParsingStats() async {
    final isReady = await _isServiceReady();
    if (!isReady) {
      return {'error': 'Service not ready'};
    }

    final recentMessages = await _getRecentBankSms(limit: 100);
    return _parserService.getParsingStats(recentMessages);
  }

  /// Enable SMS parsing
  Future<void> enableSmsService() async {
    await _settingsService.setSmsParsingEnabled(true);
  }

  /// Disable SMS parsing
  Future<void> disableSmsService() async {
    await _settingsService.setSmsParsingEnabled(false);
  }

  /// Get SMS settings
  Future<Map<String, dynamic>> getSettings() async {
    return await _settingsService.getAllSettings();
  }

  /// Update SMS settings
  Future<void> updateSettings(Map<String, dynamic> settings) async {
    await _settingsService.importSettings(settings);
  }

  /// Reset last processed time to allow reprocessing all historical messages
  Future<void> resetLastProcessedTime() async {
    await _settingsService.setLastSmsProcessedTime(
      DateTime.fromMillisecondsSinceEpoch(0), // Reset to epoch
    );
  }

  // Private helper methods

  Future<bool> _isServiceReady() async {
    final status = await initialize();
    return status['isReady'] as bool;
  }

  Future<List<app_models.SmsMessage>> _readNewMessages(DateTime? since) async {
    try {
      if (!await _permissionService.hasPermission()) {
        return [];
      }

      List<SmsMessage> messages;

      if (since != null) {
        // Try without start parameter to avoid plugin timestamp issues
        try {
          messages = await _query.querySms(count: 50);
        } catch (e) {
          // If that fails too, try getting all messages
          messages = await _query.getAllSms;
        }
      } else {
        // First time - get recent messages
        try {
          messages = await _query.querySms(count: 100);
        } catch (e) {
          messages = await _query.getAllSms;
        }
      }

      List<app_models.SmsMessage> convertedMessages = _convertToAppSmsMessages(
        messages,
      );
      final bankMessages = _filterBankSms(convertedMessages);

      return bankMessages;
    } catch (e) {
      return [];
    }
  }

  Future<List<ParsedTransaction>> _filterTransactions(
    List<ParsedTransaction> transactions,
  ) async {
    final minAmount = await _settingsService.getMinAmountThreshold();
    final enabledBanks = await _settingsService.getEnabledBanks();

    List<ParsedTransaction> filteredTransactions = [];

    for (final transaction in transactions) {
      // Filter by amount
      bool passesAmountFilter = (transaction.amount ?? 0) >= minAmount;

      // Filter by enabled banks
      bool passesBankFilter = enabledBanks.contains(transaction.bankType);

      bool passes = passesAmountFilter && passesBankFilter;

      if (passes) {
        filteredTransactions.add(transaction);
      }
    }

    return filteredTransactions;
  }

  String _generateTransactionId() {
    return 'sms_${DateTime.now().millisecondsSinceEpoch}';
  }

  String _generateDescription(ParsedTransaction parsed) {
    if (parsed.merchant != null && parsed.merchant!.isNotEmpty) {
      return parsed.merchant!;
    }

    switch (parsed.transactionType) {
      case TransactionType.upi:
        return 'UPI Transaction';
      case TransactionType.atm:
        return 'ATM Withdrawal';
      case TransactionType.transfer:
        return 'Bank Transfer';
      default:
        return parsed.transactionType == TransactionType.debit
            ? 'Payment'
            : 'Received';
    }
  }

  String _categorizeTransaction(ParsedTransaction parsed) {
    if (parsed.merchant != null) {
      final merchant = parsed.merchant!.toLowerCase();

      // Food and dining
      if (merchant.contains('restaurant') ||
          merchant.contains('food') ||
          merchant.contains('cafe') ||
          merchant.contains('hotel')) {
        return 'Food & Dining';
      }

      // Shopping
      if (merchant.contains('store') ||
          merchant.contains('shop') ||
          merchant.contains('mall') ||
          merchant.contains('amazon') ||
          merchant.contains('flipkart')) {
        return 'Shopping';
      }

      // Transportation
      if (merchant.contains('uber') ||
          merchant.contains('ola') ||
          merchant.contains('metro') ||
          merchant.contains('taxi')) {
        return 'Transportation';
      }

      // Fuel
      if (merchant.contains('petrol') ||
          merchant.contains('fuel') ||
          merchant.contains('gas') ||
          merchant.contains('hp') ||
          merchant.contains('ioc') ||
          merchant.contains('bpcl')) {
        return 'Fuel';
      }
    }

    // Default categories based on transaction type
    switch (parsed.transactionType) {
      case TransactionType.atm:
        return 'Cash';
      case TransactionType.credit:
        return 'Income';
      default:
        return 'Others';
    }
  }

  bool _isDebitTransaction(ParsedTransaction parsed) {
    switch (parsed.transactionType) {
      case TransactionType.credit:
        return false; // Credit is income
      case TransactionType.debit:
      case TransactionType.upi:
      case TransactionType.atm:
      case TransactionType.transfer:
        return true; // These are expenses
      default:
        return true; // Default to expense
    }
  }

  String _generateNotes(ParsedTransaction parsed) {
    final notes = <String>[];

    notes.add('Imported from SMS');
    notes.add('Sender: ${parsed.sender}');

    if (parsed.referenceNumber != null) {
      notes.add('Ref: ${parsed.referenceNumber}');
    }

    if (parsed.accountNumber != null) {
      notes.add('Account: ***${parsed.accountNumber}');
    }

    if (parsed.confidence < 1.0) {
      notes.add('Confidence: ${(parsed.confidence * 100).toStringAsFixed(0)}%');
    }

    return notes.join('\n');
  }

  // SMS Reading Methods

  /// Check if SMS reading is supported on this device
  Future<bool> _isSmsReadingSupported() async {
    try {
      // Try to read SMS to test if it's supported
      await _query.querySms(kinds: [SmsQueryKind.inbox], count: 1);
      return true;
    } catch (e) {
      AppLogger.debug('SMS reading not supported: $e');
      return false;
    }
  }

  /// Get recent bank-related SMS messages
  Future<List<app_models.SmsMessage>> _getRecentBankSms({
    int? limit,
    int? daysBack,
  }) async {
    try {
      if (!await _permissionService.hasPermission()) {
        return [];
      }

      List<SmsMessage> allMessages;

      if (daysBack != null) {
        // Filter by date range if specified
        final startDate = DateTime.now().subtract(Duration(days: daysBack));
        allMessages = await _query.getAllSms;
        allMessages = allMessages.where((sms) {
          return sms.date != null && sms.date!.isAfter(startDate);
        }).toList();
      } else {
        // Get all SMS messages without date filtering
        allMessages = await _query.getAllSms;
      }

      // Filter to get only the most recent messages if limit is specified
      if (limit != null && allMessages.length > limit) {
        allMessages = allMessages.take(limit).toList();
      }

      List<app_models.SmsMessage> convertedMessages = _convertToAppSmsMessages(
        allMessages,
      );

      return _filterBankSms(convertedMessages);
    } catch (e) {
      AppLogger.debug('Error reading recent bank SMS messages: $e');
      return [];
    }
  }

  /// Convert library SmsMessage objects to our app's SmsMessage objects
  List<app_models.SmsMessage> _convertToAppSmsMessages(
    List<SmsMessage> libraryMessages,
  ) {
    return libraryMessages
        .map(
          (sms) => app_models.SmsMessage(
            id: sms.id?.toString() ?? '',
            sender: sms.sender ?? '',
            body: sms.body ?? '',
            timestamp: sms.date ?? DateTime.now(),
          ),
        )
        .toList();
  }

  /// Filter SMS messages to get only bank-related ones
  List<app_models.SmsMessage> _filterBankSms(
    List<app_models.SmsMessage> messages,
  ) {
    const bankKeywords = [
      'bank',
      'debit',
      'credit',
      'account',
      'balance',
      'transaction',
      'withdrawn',
      'deposited',
      'transfer',
      'payment',
      'atm',
      'pos',
      'upi',
      'neft',
      'rtgs',
      'imps',
      'paytm',
      'gpay',
      'phonepe',
      'rupees',
      'rs.',
      'inr',
      'amount',
      'debited',
      'credited',
    ];

    const bankSenders = [
      'SBIIN',
      'HDFCBK',
      'ICICIB',
      'AXISBK',
      'KOTAKBK',
      'PNBSMS',
      'CANBNK',
      'UNIONBK',
      'BOBIND',
      'SBIN',
      'ALLBK',
      'CITIBK',
      'SCBANK',
      'YESBK',
      'INDBK',
      'IDBIBANK',
      'RBISND',
      'PAYTM',
      'ATMBKM',
      'VISA',
      'MASTER',
      'RBL',
      'RBLBNK',
      'RBLBANK',
    ];

    const bankNames = [
      'sbi',
      'hdfc',
      'icici',
      'axis',
      'kotak',
      'pnb',
      'bob',
      'canara',
      'union',
      'rbl bank',
      'state bank',
      'hdfc bank',
      'icici bank',
      'axis bank',
      'kotak bank',
      'punjab national',
      'bank of baroda',
      'canara bank',
      'union bank',
    ];

    List<app_models.SmsMessage> bankMessages = [];

    for (final sms in messages) {
      final bodyLower = sms.body.toLowerCase();
      final senderUpper = sms.sender.toUpperCase();

      // Check if sender is a known bank sender
      bool isBankSender = bankSenders.any(
        (sender) => senderUpper.contains(sender),
      );

      // Check if body contains bank-related keywords
      bool hasBankKeywords = bankKeywords.any(
        (keyword) => bodyLower.contains(keyword),
      );

      // Check if body contains bank names
      bool hasBankName = bankNames.any(
        (bankName) => bodyLower.contains(bankName),
      );

      bool isBank = isBankSender || hasBankKeywords || hasBankName;

      if (isBank) {
        bankMessages.add(sms);
      }
    }

    return bankMessages;
  }
}
