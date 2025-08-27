import '../models/bank_sms_pattern.dart';

class BankPatternService {
  static final List<BankSmsPattern> _defaultPatterns = [
    // State Bank of India (SBI)
    BankSmsPattern(
      id: 'sbi_001',
      bankType: BankType.sbi,
      bankName: 'State Bank of India',
      senderIds: ['SBI', 'SBIACCT', 'SBIINB', 'VM-SBIUPI', 'AD-SBIYNO'],
      patterns: {
        TransactionType.debit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*(?:debited|deducted)\s*from.*?(?:ending|a/c)\s*(\d+)',
          r'(?:debit|spent)\s*of\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*from.*?(\d{4})',
          r'INR\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*debited.*?(\d{4})',
        ],
        TransactionType.credit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*credited\s*to.*?(?:ending|a/c)\s*(\d+)',
          r'(?:credit|received)\s*of\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*in.*?(\d{4})',
          r'INR\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*credited.*?(\d{4})',
        ],
        TransactionType.upi: [
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*(?:sent|paid)\s*to\s*(.*?)\s*from.*?(\d{4})',
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*received\s*from\s*(.*?)\s*in.*?(\d{4})',
        ],
        TransactionType.atm: [
          r'ATM.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*withdrawn.*?(\d{4})',
        ],
      },
    ),

    // HDFC Bank
    BankSmsPattern(
      id: 'hdfc_001',
      bankType: BankType.hdfc,
      bankName: 'HDFC Bank',
      senderIds: ['HDFC', 'HDFCBK', 'VM-HDFCBK', 'AD-HDFCBK'],
      patterns: {
        TransactionType.debit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*debited\s*from.*?(\d{4})',
          r'(?:Spent|Debited)\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*at\s*(.*?)\s*on.*?(\d{4})',
        ],
        TransactionType.credit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*credited\s*to.*?(\d{4})',
          r'(?:Received|Credited)\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*in.*?(\d{4})',
        ],
        TransactionType.upi: [
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*(?:sent|paid).*?to\s*(.*?)\s*from.*?(\d{4})',
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*received.*?from\s*(.*?)\s*in.*?(\d{4})',
        ],
      },
    ),

    // ICICI Bank
    BankSmsPattern(
      id: 'icici_001',
      bankType: BankType.icici,
      bankName: 'ICICI Bank',
      senderIds: ['ICICI', 'ICICIB', 'VM-ICICIB', 'AD-ICICIB'],
      patterns: {
        TransactionType.debit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*debited\s*from.*?(\d{4})',
          r'(?:Transaction|Purchase)\s*of\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*at\s*(.*?)\s*using.*?(\d{4})',
        ],
        TransactionType.credit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*credited\s*to.*?(\d{4})',
        ],
        TransactionType.upi: [
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*(?:sent|debited).*?to\s*(.*?)\s*from.*?(\d{4})',
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*(?:received|credited).*?from\s*(.*?)\s*in.*?(\d{4})',
        ],
      },
    ),

    // Axis Bank
    BankSmsPattern(
      id: 'axis_001',
      bankType: BankType.axis,
      bankName: 'Axis Bank',
      senderIds: ['AXIS', 'AXISBK', 'VM-AXISBK', 'AD-AXISBK'],
      patterns: {
        TransactionType.debit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*debited\s*from.*?(\d{4})',
          r'(?:Spent|Paid)\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*at\s*(.*?)\s*using.*?(\d{4})',
        ],
        TransactionType.credit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*credited\s*to.*?(\d{4})',
        ],
        TransactionType.upi: [
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*(?:paid|sent).*?to\s*(.*?)\s*from.*?(\d{4})',
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*received.*?from\s*(.*?)\s*in.*?(\d{4})',
        ],
      },
    ),

    // Kotak Mahindra Bank
    BankSmsPattern(
      id: 'kotak_001',
      bankType: BankType.kotak,
      bankName: 'Kotak Mahindra Bank',
      senderIds: ['KOTAK', 'KOTAKB', 'VM-KOTAK', 'AD-KOTAK'],
      patterns: {
        TransactionType.debit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*debited\s*from.*?(\d{4})',
        ],
        TransactionType.credit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*credited\s*to.*?(\d{4})',
        ],
        TransactionType.upi: [
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*(?:paid|debited).*?to\s*(.*?)\s*from.*?(\d{4})',
          r'UPI.*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*(?:received|credited).*?from\s*(.*?)\s*in.*?(\d{4})',
        ],
      },
    ),

    // Punjab National Bank
    BankSmsPattern(
      id: 'pnb_001',
      bankType: BankType.pnb,
      bankName: 'Punjab National Bank',
      senderIds: ['PNB', 'PNBBK', 'VM-PNBBK', 'AD-PNBBK'],
      patterns: {
        TransactionType.debit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*debited\s*from.*?(\d{4})',
        ],
        TransactionType.credit: [
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*credited\s*to.*?(\d{4})',
        ],
      },
    ),

    // RBL Bank
    BankSmsPattern(
      id: 'rbl_001',
      bankType: BankType.rbl,
      bankName: 'RBL Bank',
      senderIds: ['RBL', 'RBLBNK', 'VM-RBLBNK', 'AD-RBLBNK', 'RBLBANK'],
      patterns: {
        TransactionType.debit: [
          r'a/c\s*\w+\s*is\s*debited\s*for\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*debited\s*from.*?(\w+)',
          r'debited\s*for\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        ],
        TransactionType.credit: [
          r'a/c\s*\w+\s*is\s*credited\s*with\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
          r'Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)\s*credited\s*to.*?(\w+)',
          r'credited\s*with\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
        ],
        TransactionType.upi: [
          r'UPI\s*Ref\s*(\d+).*?Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?)',
          r'debited\s*for\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?).*?UPI\s*Ref\s*(\d+)',
        ],
        TransactionType.transfer: [
          r'debited\s*for\s*Rs\.?\s*(\d+(?:,\d+)*(?:\.\d{2})?).*?credited\s*to\s*a/c\s*(\w+)',
        ],
      },
    ),
  ];

  static List<BankSmsPattern> get defaultPatterns =>
      List.unmodifiable(_defaultPatterns);

  /// Get pattern for a specific bank type
  static List<BankSmsPattern> getPatternsForBank(BankType bankType) {
    return _defaultPatterns
        .where((pattern) => pattern.bankType == bankType)
        .toList();
  }

  /// Get pattern by sender ID
  static BankSmsPattern? getPatternBySender(String senderId) {
    for (final pattern in _defaultPatterns) {
      if (pattern.senderIds.any(
        (id) => senderId.toUpperCase().contains(id.toUpperCase()),
      )) {
        return pattern;
      }
    }
    return null;
  }

  /// Check if sender ID matches any bank pattern
  static bool isBankSender(String senderId) {
    return getPatternBySender(senderId) != null;
  }

  /// Get all sender IDs from all patterns
  static List<String> getAllSenderIds() {
    return _defaultPatterns
        .expand((pattern) => pattern.senderIds)
        .toSet()
        .toList();
  }

  /// Get patterns for a specific transaction type
  static List<String> getPatternsForTransactionType(TransactionType type) {
    final allPatterns = <String>[];
    for (final bankPattern in _defaultPatterns) {
      if (bankPattern.patterns.containsKey(type)) {
        allPatterns.addAll(bankPattern.patterns[type]!);
      }
    }
    return allPatterns;
  }

  /// Add custom pattern (for user-defined patterns)
  static void addCustomPattern(BankSmsPattern pattern) {
    _defaultPatterns.add(pattern);
  }

  /// Remove custom pattern
  static void removeCustomPattern(String patternId) {
    _defaultPatterns.removeWhere((pattern) => pattern.id == patternId);
  }

  /// Update pattern active status
  static void updatePatternStatus(String patternId, bool isActive) {
    final index = _defaultPatterns.indexWhere(
      (pattern) => pattern.id == patternId,
    );
    if (index != -1) {
      final oldPattern = _defaultPatterns[index];
      _defaultPatterns[index] = BankSmsPattern(
        id: oldPattern.id,
        bankType: oldPattern.bankType,
        bankName: oldPattern.bankName,
        senderIds: oldPattern.senderIds,
        patterns: oldPattern.patterns,
        isActive: isActive,
      );
    }
  }
}
