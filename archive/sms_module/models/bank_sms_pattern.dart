enum TransactionType { debit, credit, upi, atm, transfer, unknown }

enum BankType {
  sbi,
  hdfc,
  icici,
  axis,
  kotak,
  pnb,
  bob,
  canara,
  union,
  rbl,
  other,
}

class BankSmsPattern {
  final String id;
  final BankType bankType;
  final String bankName;
  final List<String> senderIds; // SMS sender IDs for this bank
  final Map<TransactionType, List<String>>
  patterns; // Regex patterns for each transaction type
  final bool isActive;

  const BankSmsPattern({
    required this.id,
    required this.bankType,
    required this.bankName,
    required this.senderIds,
    required this.patterns,
    this.isActive = true,
  });

  factory BankSmsPattern.fromJson(Map<String, dynamic> json) {
    return BankSmsPattern(
      id: json['id'] as String,
      bankType: BankType.values.firstWhere(
        (e) => e.toString() == json['bankType'],
        orElse: () => BankType.other,
      ),
      bankName: json['bankName'] as String,
      senderIds: List<String>.from(json['senderIds'] as List),
      patterns: (json['patterns'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(
          TransactionType.values.firstWhere(
            (e) => e.toString() == key,
            orElse: () => TransactionType.unknown,
          ),
          List<String>.from(value as List),
        ),
      ),
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bankType': bankType.toString(),
      'bankName': bankName,
      'senderIds': senderIds,
      'patterns': patterns.map((key, value) => MapEntry(key.toString(), value)),
      'isActive': isActive,
    };
  }
}
