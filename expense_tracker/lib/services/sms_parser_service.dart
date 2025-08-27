import '../models/sms_message.dart';
import '../models/parsed_transaction.dart';
import '../models/bank_sms_pattern.dart';
import 'bank_pattern_service.dart';

class SmsParserService {
  /// Parse a single SMS message into a transaction
  ParsedTransaction? parseSmsMessage(SmsMessage sms) {
    // Find matching bank pattern
    final pattern = BankPatternService.getPatternBySender(sms.sender);
    if (pattern == null || !pattern.isActive) {
      return null;
    }

    // Try to parse with each transaction type pattern
    for (final transactionType in TransactionType.values) {
      if (pattern.patterns.containsKey(transactionType)) {
        final patterns = pattern.patterns[transactionType]!;

        for (final regexPattern in patterns) {
          final match = _tryParseWithPattern(
            sms,
            regexPattern,
            transactionType,
            pattern,
          );
          if (match != null) {
            return match;
          }
        }
      }
    }

    return null;
  }

  /// Parse multiple SMS messages
  List<ParsedTransaction> parseSmsMessages(List<SmsMessage> messages) {
    final parsedTransactions = <ParsedTransaction>[];

    for (final sms in messages) {
      final parsed = parseSmsMessage(sms);
      if (parsed != null) {
        parsedTransactions.add(parsed);
      }
    }

    return parsedTransactions;
  }

  /// Try to parse SMS with a specific pattern
  ParsedTransaction? _tryParseWithPattern(
    SmsMessage sms,
    String pattern,
    TransactionType transactionType,
    BankSmsPattern bankPattern,
  ) {
    try {
      final regex = RegExp(pattern, caseSensitive: false);
      final match = regex.firstMatch(sms.body);

      if (match == null) {
        return null;
      }

      // Extract amount (group 1 is usually the amount)
      final amountStr = match.group(1);
      if (amountStr == null) {
        return null;
      }

      final amount = _parseAmount(amountStr);
      if (amount == null || amount <= 0) {
        return null;
      }

      // Extract merchant/payee (group 2 is usually merchant)
      final merchant = match.groupCount >= 2 ? match.group(2) : null;

      // Extract account number (usually last 4 digits)
      final accountNumber = match.groupCount >= 3 ? match.group(3) : null;

      // Calculate confidence score
      final confidence = _calculateConfidence(sms, match, pattern);

      // Extract additional details
      final additionalDetails = _extractAdditionalDetails(sms.body);

      return ParsedTransaction(
        smsId: sms.id,
        sender: sms.sender,
        originalMessage: sms.body,
        smsTimestamp: sms.timestamp,
        amount: amount,
        currency: 'INR', // Default to INR for Indian banks
        merchant: _cleanMerchantName(merchant),
        accountNumber: accountNumber,
        transactionType: transactionType,
        bankType: bankPattern.bankType,
        transactionDate: _extractTransactionDate(sms.body) ?? sms.timestamp,
        referenceNumber: additionalDetails['referenceNumber'],
        balance: additionalDetails['balance'],
        upiId: additionalDetails['upiId'],
        confidence: confidence,
        matchedPatterns: [pattern],
        requiresReview: confidence < 0.8,
      );
    } catch (e) {
      print('Error parsing SMS with pattern: $e');
      return null;
    }
  }

  /// Parse amount string to double
  double? _parseAmount(String amountStr) {
    try {
      // Remove currency symbols and commas
      final cleanAmount = amountStr
          .replaceAll(RegExp(r'[^\d.]'), '')
          .replaceAll(',', '');

      return double.tryParse(cleanAmount);
    } catch (e) {
      return null;
    }
  }

  /// Calculate confidence score based on various factors
  double _calculateConfidence(
    SmsMessage sms,
    RegExpMatch match,
    String pattern,
  ) {
    double confidence = 0.5; // Base confidence

    // Higher confidence for known senders
    if (BankPatternService.isBankSender(sms.sender)) {
      confidence += 0.3;
    }

    // Higher confidence for complete matches
    if (match.groupCount >= 2) {
      confidence += 0.1;
    }

    // Higher confidence for patterns with specific keywords
    final body = sms.body.toLowerCase();
    if (body.contains('debited') || body.contains('credited')) {
      confidence += 0.1;
    }

    if (body.contains('upi') ||
        body.contains('imps') ||
        body.contains('neft')) {
      confidence += 0.05;
    }

    // Reduce confidence for unusual patterns
    if (body.length < 50) {
      confidence -= 0.1;
    }

    return confidence.clamp(0.0, 1.0);
  }

  /// Extract additional details from SMS body
  Map<String, dynamic> _extractAdditionalDetails(String body) {
    final details = <String, dynamic>{};

    // Extract reference number
    final refMatch = RegExp(
      r'(?:ref|txn|transaction)[\s#:]*([a-zA-Z0-9]+)',
      caseSensitive: false,
    ).firstMatch(body);
    if (refMatch != null) {
      details['referenceNumber'] = refMatch.group(1);
    }

    // Extract balance
    final balanceMatch = RegExp(
      r'(?:balance|bal)[\s:]*(?:rs\.?\s*)?(\d+(?:,\d+)*(?:\.\d{2})?)',
      caseSensitive: false,
    ).firstMatch(body);
    if (balanceMatch != null) {
      details['balance'] = _parseAmount(balanceMatch.group(1)!);
    }

    // Extract UPI ID
    final upiMatch = RegExp(
      r'(\w+@\w+)',
      caseSensitive: false,
    ).firstMatch(body);
    if (upiMatch != null) {
      details['upiId'] = upiMatch.group(1);
    }

    return details;
  }

  /// Extract transaction date from SMS body
  DateTime? _extractTransactionDate(String body) {
    // Try to find date patterns in the SMS
    final datePatterns = [
      RegExp(r'(\d{1,2})[/-](\d{1,2})[/-](\d{2,4})'),
      RegExp(
        r'(\d{1,2})\s+(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)\s+(\d{2,4})',
        caseSensitive: false,
      ),
    ];

    for (final pattern in datePatterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        try {
          // Parse date based on pattern
          return _parseDate(match);
        } catch (e) {
          continue;
        }
      }
    }

    return null;
  }

  /// Parse date from regex match
  DateTime? _parseDate(RegExpMatch match) {
    try {
      if (match.groupCount >= 3) {
        final part1 = match.group(1)!;
        final part2 = match.group(2)!;
        final part3 = match.group(3)!;

        // Check if it's month name format
        if (RegExp(r'[a-zA-Z]').hasMatch(part2)) {
          final monthMap = {
            'jan': 1,
            'feb': 2,
            'mar': 3,
            'apr': 4,
            'may': 5,
            'jun': 6,
            'jul': 7,
            'aug': 8,
            'sep': 9,
            'oct': 10,
            'nov': 11,
            'dec': 12,
          };
          final month = monthMap[part2.toLowerCase()];
          if (month != null) {
            final day = int.parse(part1);
            var year = int.parse(part3);
            if (year < 100) year += 2000;

            return DateTime(year, month, day);
          }
        } else {
          // Assume DD/MM/YYYY or DD-MM-YYYY format
          final day = int.parse(part1);
          final month = int.parse(part2);
          var year = int.parse(part3);
          if (year < 100) year += 2000;

          return DateTime(year, month, day);
        }
      }
    } catch (e) {
      // Ignore parsing errors
    }

    return null;
  }

  /// Clean and normalize merchant name
  String? _cleanMerchantName(String? merchant) {
    if (merchant == null || merchant.trim().isEmpty) {
      return null;
    }

    // Remove common prefixes and suffixes
    var cleaned = merchant
        .trim()
        .replaceAll(RegExp(r'^(at|to|from)\s+', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+(on|at|using).*$', caseSensitive: false), '');

    // Remove card numbers and account numbers
    cleaned = cleaned.replaceAll(RegExp(r'\*+\d+'), '');

    // Remove extra spaces
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

    return cleaned.isNotEmpty ? cleaned : null;
  }

  /// Get parsing statistics for debugging
  Map<String, dynamic> getParsingStats(List<SmsMessage> messages) {
    final stats = {
      'totalMessages': messages.length,
      'bankMessages': 0,
      'parsedTransactions': 0,
      'highConfidence': 0,
      'needsReview': 0,
      'byBank': <String, int>{},
      'byTransactionType': <String, int>{},
    };

    var bankMessages = 0;
    var parsedCount = 0;
    var highConfidenceCount = 0;
    var needsReviewCount = 0;
    final byBank = <String, int>{};
    final byTransactionType = <String, int>{};

    for (final sms in messages) {
      if (BankPatternService.isBankSender(sms.sender)) {
        bankMessages++;

        final parsed = parseSmsMessage(sms);
        if (parsed != null) {
          parsedCount++;

          if (parsed.isHighConfidence) {
            highConfidenceCount++;
          }

          if (parsed.needsManualReview) {
            needsReviewCount++;
          }

          // Count by bank
          final bankName = parsed.bankType.toString();
          byBank[bankName] = (byBank[bankName] ?? 0) + 1;

          // Count by transaction type
          final typeName = parsed.transactionType.toString();
          byTransactionType[typeName] = (byTransactionType[typeName] ?? 0) + 1;
        }
      }
    }

    stats['bankMessages'] = bankMessages;
    stats['parsedTransactions'] = parsedCount;
    stats['highConfidence'] = highConfidenceCount;
    stats['needsReview'] = needsReviewCount;
    stats['byBank'] = byBank;
    stats['byTransactionType'] = byTransactionType;

    return stats;
  }
}
