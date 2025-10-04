import 'package:flutter_sms_inbox/flutter_sms_inbox.dart';
import '../utils/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/sms_message.dart' as app_models;

class SmsReaderService {
  final SmsQuery _query = SmsQuery();

  /// Get all SMS messages from the device
  Future<List<app_models.SmsMessage>> getAllSmsMessages({int? limit}) async {
    try {
      List<SmsMessage> messages = await _query.getAllSms;

      // Filter to get only the most recent messages if limit is specified
      if (limit != null && messages.length > limit) {
        messages = messages.take(limit).toList();
      }

      var result = messages
          .map(
            (sms) => app_models.SmsMessage(
              id: sms.id?.toString() ?? '',
              sender: sms.sender ?? '',
              body: sms.body ?? '',
              timestamp: sms.date ?? DateTime.now(),
            ),
          )
          .toList();

      // Sort by timestamp in descending order (newest first)
      result.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return result;
    } catch (e) {
      AppLogger.debug('Error reading SMS messages: $e');
      return [];
    }
  }

  /// Get SMS messages from a specific sender
  Future<List<app_models.SmsMessage>> getSmsFromSender(
    String sender, {
    int? limit,
  }) async {
    try {
      List<SmsMessage> messages = await _query.querySms(
        address: sender,
        count: limit ?? 50,
      );

      var result = messages
          .map(
            (sms) => app_models.SmsMessage(
              id: sms.id?.toString() ?? '',
              sender: sms.sender ?? '',
              body: sms.body ?? '',
              timestamp: sms.date ?? DateTime.now(),
            ),
          )
          .toList();

      // Sort by timestamp in descending order (newest first)
      result.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return result;
    } catch (e) {
      AppLogger.debug('Error reading SMS messages from $sender: $e');
      return [];
    }
  }

  /// Get SMS messages received after a certain date
  Future<List<app_models.SmsMessage>> getRecentSmsMessages(
    DateTime since,
  ) async {
    try {
      List<SmsMessage> allMessages = await _query.getAllSms;

      var filteredMessages = allMessages
          .where((sms) => sms.date != null && sms.date!.isAfter(since))
          .toList();

      var result = filteredMessages
          .map(
            (sms) => app_models.SmsMessage(
              id: sms.id?.toString() ?? '',
              sender: sms.sender ?? '',
              body: sms.body ?? '',
              timestamp: sms.date ?? DateTime.now(),
            ),
          )
          .toList();

      // Sort by timestamp in descending order (newest first)
      result.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return result;
    } catch (e) {
      AppLogger.debug('Error reading recent SMS messages: $e');
      return [];
    }
  }

  /// Get SMS messages containing specific keywords
  Future<List<app_models.SmsMessage>> searchSmsMessages(
    List<String> keywords,
  ) async {
    try {
      List<SmsMessage> allMessages = await _query.getAllSms;

      var filteredMessages = allMessages.where((sms) {
        if (sms.body == null) return false;
        String body = sms.body!.toLowerCase();
        return keywords.any((keyword) => body.contains(keyword.toLowerCase()));
      }).toList();

      var result = filteredMessages
          .map(
            (sms) => app_models.SmsMessage(
              id: sms.id?.toString() ?? '',
              sender: sms.sender ?? '',
              body: sms.body ?? '',
              timestamp: sms.date ?? DateTime.now(),
            ),
          )
          .toList();

      // Sort by timestamp in descending order (newest first)
      result.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return result;
    } catch (e) {
      AppLogger.debug('Error searching SMS messages: $e');
      return [];
    }
  }

  /// Get bank-related SMS messages
  Future<List<app_models.SmsMessage>> getBankSmsMessages() async {
    // Common bank-related keywords
    const bankKeywords = [
      'debited',
      'credited',
      'transaction',
      'transfer',
      'payment',
      'balance',
      'account',
      'bank',
      'atm',
      'upi',
      'neft',
      'rtgs',
      'imps',
      'withdrawal',
      'deposit',
      'amount',
      'rs.',
      'rs ',
      'inr',
      'rupees',
      'spent',
      'received',
      'refund',
      'cashback',
    ];

    return await searchSmsMessages(bankKeywords);
  }

  /// Check if SMS permission is granted
  Future<bool> hasSmsPermission() async {
    try {
      final status = await Permission.sms.status;
      return status.isGranted;
    } catch (e) {
      AppLogger.debug('Error checking SMS permission: $e');
      return false;
    }
  }

  /// Request SMS permission
  Future<bool> requestSmsPermission() async {
    try {
      final status = await Permission.sms.request();
      return status.isGranted;
    } catch (e) {
      AppLogger.debug('Error requesting SMS permission: $e');
      return false;
    }
  }

  /// Check and request SMS permission if needed
  Future<bool> ensureSmsPermission() async {
    bool hasPermission = await hasSmsPermission();
    if (!hasPermission) {
      hasPermission = await requestSmsPermission();
    }
    return hasPermission;
  }

  /// Get inbox SMS messages using the correct API
  Future<List<app_models.SmsMessage>> getInboxMessages({int? limit}) async {
    try {
      List<SmsMessage> messages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: limit ?? 100,
      );

      var result = messages
          .map(
            (sms) => app_models.SmsMessage(
              id: sms.id?.toString() ?? '',
              sender: sms.sender ?? '',
              body: sms.body ?? '',
              timestamp: sms.date ?? DateTime.now(),
            ),
          )
          .toList();

      // Sort by timestamp in descending order (newest first)
      result.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return result;
    } catch (e) {
      AppLogger.debug('Error reading inbox messages: $e');
      return [];
    }
  }

  /// Get SMS messages from specific time range
  Future<List<app_models.SmsMessage>> getSmsInDateRange({
    required DateTime start,
    required DateTime end,
    int? limit,
  }) async {
    try {
      List<SmsMessage> allMessages = await _query.querySms(
        kinds: [SmsQueryKind.inbox],
        count: limit ?? 500, // Get more messages for filtering
      );

      // Filter by date range
      var filteredMessages = allMessages.where((sms) {
        final date = sms.date ?? DateTime.now();
        return date.isAfter(start) && date.isBefore(end);
      }).toList();

      var result = filteredMessages
          .map(
            (sms) => app_models.SmsMessage(
              id: sms.id?.toString() ?? '',
              sender: sms.sender ?? '',
              body: sms.body ?? '',
              timestamp: sms.date ?? DateTime.now(),
            ),
          )
          .toList();

      // Sort by timestamp in descending order (newest first)
      result.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return result;
    } catch (e) {
      AppLogger.debug('Error reading SMS messages in date range: $e');
      return [];
    }
  }

  /// Filter SMS messages that are likely bank/financial messages
  List<app_models.SmsMessage> filterBankSms(
    List<app_models.SmsMessage> messages,
  ) {
    final bankKeywords = [
      // Bank codes and names
      'sbi', 'hdfc', 'icici', 'axis', 'kotak', 'pnb', 'bob', 'canara', 'union',
      'bank', 'banking',

      // Transaction keywords
      'debited', 'credited', 'transaction', 'transfer', 'payment', 'upi',
      'atm', 'withdraw', 'deposit', 'balance', 'account',

      // Amount patterns
      'rs', 'inr', 'rupees',

      // Common sender patterns
      'vm-', 'ad-', 'jk-', 'bp-', 'tm-', 'ax-', 'hd-', 'sb-',
    ];

    return messages.where((sms) {
      final senderLower = sms.sender.toLowerCase();
      final bodyLower = sms.body.toLowerCase();

      // Check if sender contains bank identifiers
      final hasBankSender = bankKeywords.any(
        (keyword) => senderLower.contains(keyword),
      );

      // Check if message body contains financial keywords
      final hasBankContent = bankKeywords.any(
        (keyword) => bodyLower.contains(keyword),
      );

      // Check for amount patterns (Rs. or numbers with decimals)
      final hasAmountPattern = RegExp(
        r'(rs\.?\s*\d+|\d+\.\d{2})',
      ).hasMatch(bodyLower);

      return hasBankSender || (hasBankContent && hasAmountPattern);
    }).toList();
  }

  /// Get recent bank SMS messages (configurable days, default to all messages)
  Future<List<app_models.SmsMessage>> getRecentBankSms({
    int? limit,
    int? daysBack,
  }) async {
    if (daysBack != null) {
      final startDate = DateTime.now().subtract(Duration(days: daysBack));
      final allMessages = await getSmsInDateRange(
        start: startDate,
        end: DateTime.now(),
        limit: limit,
      );
      return filterBankSms(allMessages);
    } else {
      // Get all bank SMS messages without date filtering
      final allMessages = await getAllSmsMessages(limit: limit);
      return filterBankSms(allMessages);
    }
  }

  /// Check if SMS reading is supported on this device
  Future<bool> isSmsReadingSupported() async {
    try {
      // Try to read SMS to test if it's supported
      await _query.querySms(kinds: [SmsQueryKind.inbox], count: 1);
      return true;
    } catch (e) {
      AppLogger.debug('SMS reading not supported: $e');
      return false;
    }
  }
}
