class Transaction {
  final String id;
  final String accountId;
  final String description;
  final double amount;
  final String originalCurrency;
  final double convertedAmount;
  final String category;
  final String? categoryId; // Reference to categories_v2 table (UUID)
  final String? forWhom;
  final String? forWhomId; // Reference to for_whom_v2 table (UUID)
  final bool isDebit; // true = expense, false = income
  final DateTime timestamp;
  final String? notes;
  final String? receiptPath;
  final String? incomeSource; // For categorizing income streams

  const Transaction({
    required this.id,
    required this.accountId,
    required this.description,
    required this.amount,
    required this.originalCurrency,
    required this.convertedAmount,
    required this.category,
    this.categoryId,
    this.forWhom,
    this.forWhomId,
    required this.isDebit,
    required this.timestamp,
    this.notes,
    this.receiptPath,
    this.incomeSource,
  });

  Transaction copyWith({
    String? id,
    String? accountId,
    String? description,
    double? amount,
    String? originalCurrency,
    double? convertedAmount,
    String? category,
    String? categoryId,
    String? forWhom,
    String? forWhomId,
    bool? isDebit,
    DateTime? timestamp,
    String? notes,
    String? receiptPath,
    String? incomeSource,
  }) {
    return Transaction(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      originalCurrency: originalCurrency ?? this.originalCurrency,
      convertedAmount: convertedAmount ?? this.convertedAmount,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      forWhom: forWhom ?? this.forWhom,
      forWhomId: forWhomId ?? this.forWhomId,
      isDebit: isDebit ?? this.isDebit,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
      receiptPath: receiptPath ?? this.receiptPath,
      incomeSource: incomeSource ?? this.incomeSource,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'account_id': accountId,
      'description': description,
      'amount': amount,
      'original_currency': originalCurrency,
      'converted_amount': convertedAmount,
      'category': category,
      'category_id': categoryId,
      'for_whom': forWhom,
      'for_whom_id': forWhomId,
      'is_debit': isDebit ? 1 : 0,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'notes': notes,
      'receipt_path': receiptPath,
      'income_source': incomeSource,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      accountId: map['account_id'],
      description: map['description'],
      amount: map['amount'].toDouble(),
      originalCurrency: map['original_currency'],
      convertedAmount: map['converted_amount'].toDouble(),
      category: map['category'],
      categoryId: map['category_id'],
      forWhom: map['for_whom'],
      forWhomId: map['for_whom_id'],
      isDebit: map['is_debit'] == 1,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      notes: map['notes'],
      receiptPath: map['receipt_path'],
      incomeSource: map['income_source'],
    );
  }

  @override
  String toString() {
    return 'Transaction{id: $id, description: $description, amount: $amount, isDebit: $isDebit, timestamp: $timestamp}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Transaction &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
