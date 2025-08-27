import '../models/sms_message.dart' as app_models;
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
    print('SMS_DEBUG: ========== STARTING SMS PROCESSING ==========');

    final isReady = await _isServiceReady();
    if (!isReady) {
      print('SMS_DEBUG: Service not ready, returning empty list');
      return [];
    }

    try {
      // Get last processed time
      final lastProcessed = await _settingsService.getLastSmsProcessedTime();
      final now = DateTime.now();

      print('SMS_DEBUG: Last processed time: $lastProcessed');
      print('SMS_DEBUG: Current time: $now');

      // Read new SMS messages
      final messages = await _readNewMessages(lastProcessed);
      print('SMS_DEBUG: Found ${messages.length} bank SMS messages');

      // Parse transactions from SMS
      final parsedTransactions = _parserService.parseSmsMessages(messages);
      print(
        'SMS_DEBUG: Parsed ${parsedTransactions.length} transactions from SMS',
      );

      // Log each parsed transaction
      for (int i = 0; i < parsedTransactions.length; i++) {
        final tx = parsedTransactions[i];
        print('SMS_DEBUG: Transaction #${i + 1}:');
        print('SMS_DEBUG:   Bank: ${tx.bankType}');
        print('SMS_DEBUG:   Type: ${tx.transactionType}');
        print('SMS_DEBUG:   Amount: ${tx.amount} ${tx.currency}');
        print('SMS_DEBUG:   Merchant: ${tx.merchant}');
        print(
          'SMS_DEBUG:   From SMS: "${tx.originalMessage.length > 100 ? tx.originalMessage.substring(0, 100) + "..." : tx.originalMessage}"',
        );
      }

      // Filter based on settings
      final filteredTransactions = await _filterTransactions(
        parsedTransactions,
      );
      print(
        'SMS_DEBUG: After filtering: ${filteredTransactions.length} transactions remain',
      );

      // Update last processed time
      await _settingsService.setLastSmsProcessedTime(now);

      print('SMS_DEBUG: ========== SMS PROCESSING COMPLETE ==========');
      return filteredTransactions;
    } catch (e) {
      print('SMS_DEBUG: Error processing SMS messages: $e');
      return [];
    }
  }

  /// Get recent bank SMS messages for review
  Future<List<app_models.SmsMessage>> getRecentBankSms({int? limit}) async {
    final isReady = await _isServiceReady();
    if (!isReady) {
      return [];
    }

    return await _getRecentBankSms(limit: limit);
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

  // Private helper methods

  Future<bool> _isServiceReady() async {
    final status = await initialize();
    print('SMS_DEBUG: Service readiness check:');
    print('SMS_DEBUG:   Has permission: ${status['hasPermission']}');
    print('SMS_DEBUG:   Settings enabled: ${status['settingsEnabled']}');
    print('SMS_DEBUG:   Is supported: ${status['isSupported']}');
    print('SMS_DEBUG:   Is ready: ${status['isReady']}');
    return status['isReady'] as bool;
  }

  Future<List<app_models.SmsMessage>> _readNewMessages(DateTime? since) async {
    try {
      if (!await _permissionService.hasPermission()) {
        print('SMS_DEBUG: No SMS permission granted');
        return [];
      }

      List<SmsMessage> messages;

      if (since != null) {
        print('SMS_DEBUG: Querying SMS since: $since');
        final startTime = since.millisecondsSinceEpoch;
        print('SMS_DEBUG: Start timestamp: $startTime');
        // Try without start parameter first to see if plugin works
        print('SMS_DEBUG: Attempting query without start parameter...');
        try {
          messages = await _query.querySms(count: 50);
          print(
            'SMS_DEBUG: Success! Got ${messages.length} messages without start parameter',
          );
        } catch (e) {
          print('SMS_DEBUG: Query without start also failed: $e');
          // If that fails too, try with a simpler approach
          messages = await _query.getAllSms;
        }
      } else {
        // First time - get all messages (we'll filter by date later)
        print('SMS_DEBUG: First time query - getting all messages');
        try {
          messages = await _query.querySms(count: 100);
          print('SMS_DEBUG: Got ${messages.length} total messages');
        } catch (e) {
          print('SMS_DEBUG: querySms failed, trying getAllSms: $e');
          messages = await _query.getAllSms;
          print('SMS_DEBUG: getAllSms returned ${messages.length} messages');
        }
      }

      print('SMS_DEBUG: Total SMS messages retrieved: ${messages.length}');

      // Log first few messages for debugging
      for (int i = 0; i < messages.length && i < 10; i++) {
        final msg = messages[i];
        print(
          'SMS_DEBUG: Message $i - Sender: "${msg.sender}", Body preview: "${msg.body?.substring(0, msg.body!.length > 50 ? 50 : msg.body!.length)}..."',
        );
      }

      List<app_models.SmsMessage> convertedMessages = _convertToAppSmsMessages(
        messages,
      );
      final bankMessages = _filterBankSms(convertedMessages);

      print(
        'SMS_DEBUG: After bank filtering: ${bankMessages.length} bank messages found',
      );

      return bankMessages;
    } catch (e) {
      print('SMS_DEBUG: Error reading new SMS messages: $e');
      return [];
    }
  }

  Future<List<ParsedTransaction>> _filterTransactions(
    List<ParsedTransaction> transactions,
  ) async {
    print('SMS_DEBUG: ========== FILTERING TRANSACTIONS ==========');
    final minAmount = await _settingsService.getMinAmountThreshold();
    final enabledBanks = await _settingsService.getEnabledBanks();

    print('SMS_DEBUG: Filter settings:');
    print('SMS_DEBUG:   Min amount threshold: $minAmount');
    print('SMS_DEBUG:   Enabled banks: $enabledBanks');

    List<ParsedTransaction> filteredTransactions = [];

    for (int i = 0; i < transactions.length; i++) {
      final transaction = transactions[i];

      // Filter by amount
      bool passesAmountFilter = (transaction.amount ?? 0) >= minAmount;

      // Filter by enabled banks
      bool passesBankFilter = enabledBanks.contains(transaction.bankType);

      bool passes = passesAmountFilter && passesBankFilter;

      print('SMS_DEBUG: Transaction #${i + 1} filter result:');
      print(
        'SMS_DEBUG:   Amount: ${transaction.amount} (passes: $passesAmountFilter)',
      );
      print(
        'SMS_DEBUG:   Bank: ${transaction.bankType} (passes: $passesBankFilter)',
      );
      print('SMS_DEBUG:   Overall: ${passes ? "✅ PASS" : "❌ FAIL"}');

      if (passes) {
        filteredTransactions.add(transaction);
      }
    }

    print(
      'SMS_DEBUG: Filtering complete: ${filteredTransactions.length}/${transactions.length} transactions passed',
    );
    print('SMS_DEBUG: ========== FILTERING COMPLETE ==========');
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
      print('SMS reading not supported: $e');
      return false;
    }
  }

  /// Get recent bank-related SMS messages
  Future<List<app_models.SmsMessage>> _getRecentBankSms({int? limit}) async {
    try {
      if (!await _permissionService.hasPermission()) {
        return [];
      }

      List<SmsMessage> allMessages = await _query.getAllSms;

      // Filter to get only the most recent messages if limit is specified
      if (limit != null && allMessages.length > limit) {
        allMessages = allMessages.take(limit).toList();
      }

      List<app_models.SmsMessage> convertedMessages = _convertToAppSmsMessages(
        allMessages,
      );

      return _filterBankSms(convertedMessages);
    } catch (e) {
      print('Error reading recent bank SMS messages: $e');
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
    print(
      'SMS_DEBUG: Starting bank SMS filtering on ${messages.length} messages',
    );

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

    for (int i = 0; i < messages.length; i++) {
      final sms = messages[i];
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
        print('SMS_DEBUG: ✅ BANK MESSAGE #${bankMessages.length}:');
        print('SMS_DEBUG:   Sender: "${sms.sender}"');
        print('SMS_DEBUG:   Body: "${sms.body}"');
        print(
          'SMS_DEBUG:   Reason: ${isBankSender
              ? "Bank Sender"
              : hasBankKeywords
              ? "Bank Keywords"
              : "Bank Name"}',
        );
        print('SMS_DEBUG:   Timestamp: ${sms.timestamp}');
        print('SMS_DEBUG: ');
      } else {
        // Log first few non-bank messages for comparison
        if (i < 5) {
          print('SMS_DEBUG: ❌ Non-bank message:');
          print('SMS_DEBUG:   Sender: "${sms.sender}"');
          print(
            'SMS_DEBUG:   Body preview: "${sms.body.length > 50 ? sms.body.substring(0, 50) + "..." : sms.body}"',
          );
        }
      }
    }

    print(
      'SMS_DEBUG: Bank filtering complete - Found ${bankMessages.length} bank messages out of ${messages.length} total',
    );
    return bankMessages;
  }
}
