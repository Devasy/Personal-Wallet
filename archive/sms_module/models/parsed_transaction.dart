import 'bank_sms_pattern.dart';

class ParsedTransaction {
  final String smsId;
  final String sender;
  final String originalMessage;
  final DateTime smsTimestamp;

  // Parsed transaction data
  final double? amount;
  final String? currency;
  final String? merchant;
  final String? accountNumber;
  final TransactionType transactionType;
  final BankType bankType;
  final DateTime? transactionDate;
  final String? referenceNumber;
  final double? balance;
  final String? upiId;

  // Parsing metadata
  final double confidence; // 0.0 to 1.0
  final List<String> matchedPatterns;
  final bool requiresReview;

  const ParsedTransaction({
    required this.smsId,
    required this.sender,
    required this.originalMessage,
    required this.smsTimestamp,
    this.amount,
    this.currency,
    this.merchant,
    this.accountNumber,
    required this.transactionType,
    required this.bankType,
    this.transactionDate,
    this.referenceNumber,
    this.balance,
    this.upiId,
    required this.confidence,
    required this.matchedPatterns,
    required this.requiresReview,
  });

  factory ParsedTransaction.fromJson(Map<String, dynamic> json) {
    return ParsedTransaction(
      smsId: json['smsId'] as String,
      sender: json['sender'] as String,
      originalMessage: json['originalMessage'] as String,
      smsTimestamp: DateTime.fromMillisecondsSinceEpoch(
        json['smsTimestamp'] as int,
      ),
      amount: json['amount'] as double?,
      currency: json['currency'] as String?,
      merchant: json['merchant'] as String?,
      accountNumber: json['accountNumber'] as String?,
      transactionType: TransactionType.values.firstWhere(
        (e) => e.toString() == json['transactionType'],
        orElse: () => TransactionType.unknown,
      ),
      bankType: BankType.values.firstWhere(
        (e) => e.toString() == json['bankType'],
        orElse: () => BankType.other,
      ),
      transactionDate: json['transactionDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['transactionDate'] as int)
          : null,
      referenceNumber: json['referenceNumber'] as String?,
      balance: json['balance'] as double?,
      upiId: json['upiId'] as String?,
      confidence: json['confidence'] as double,
      matchedPatterns: List<String>.from(json['matchedPatterns'] as List),
      requiresReview: json['requiresReview'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'smsId': smsId,
      'sender': sender,
      'originalMessage': originalMessage,
      'smsTimestamp': smsTimestamp.millisecondsSinceEpoch,
      'amount': amount,
      'currency': currency,
      'merchant': merchant,
      'accountNumber': accountNumber,
      'transactionType': transactionType.toString(),
      'bankType': bankType.toString(),
      'transactionDate': transactionDate?.millisecondsSinceEpoch,
      'referenceNumber': referenceNumber,
      'balance': balance,
      'upiId': upiId,
      'confidence': confidence,
      'matchedPatterns': matchedPatterns,
      'requiresReview': requiresReview,
    };
  }

  bool get isValid => amount != null && amount! > 0;

  bool get isHighConfidence => confidence >= 0.8;

  bool get needsManualReview => requiresReview || confidence < 0.6;

  @override
  String toString() {
    return 'ParsedTransaction(amount: $amount, merchant: $merchant, type: $transactionType, confidence: $confidence)';
  }
}
