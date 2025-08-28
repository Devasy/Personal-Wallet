class Account {
  final String id;
  final String name;
  final AccountType type;
  final double balance;
  final double initialBalance;
  final String currencyCode;
  final int color;
  final DateTime createdAt;
  final bool isActive;
  final bool isDebt;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    this.initialBalance = 0.0,
    required this.currencyCode,
    required this.color,
    required this.createdAt,
    this.isActive = true,
    this.isDebt = false,
  });

  Account copyWith({
    String? id,
    String? name,
    AccountType? type,
    double? balance,
    double? initialBalance,
    String? currencyCode,
    int? color,
    DateTime? createdAt,
    bool? isActive,
    bool? isDebt,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      initialBalance: initialBalance ?? this.initialBalance,
      currencyCode: currencyCode ?? this.currencyCode,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      isDebt: isDebt ?? this.isDebt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'balance': balance,
      'initial_balance': initialBalance,
      'currency_code': currencyCode,
      'color': color,
      'created_at': createdAt.millisecondsSinceEpoch,
      'is_active': isActive ? 1 : 0,
      'is_debt': isDebt ? 1 : 0,
    };
  }

  factory Account.fromMap(Map<String, dynamic> map) {
    return Account(
      id: map['id'],
      name: map['name'],
      type: AccountType.values.firstWhere((e) => e.name == map['type']),
      balance: map['balance'].toDouble(),
      initialBalance: (map['initial_balance'] as num?)?.toDouble() ?? 0.0,
      currencyCode: map['currency_code'],
      color: map['color'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      isActive: map['is_active'] == 1,
      isDebt: map['is_debt'] == 1,
    );
  }

  @override
  String toString() {
    return 'Account{id: $id, name: $name, type: $type, balance: $balance}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Account && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

enum AccountType { checking, savings, creditCard, cash, investment, debt }

extension AccountTypeExtension on AccountType {
  String get displayName {
    switch (this) {
      case AccountType.checking:
        return 'Checking';
      case AccountType.savings:
        return 'Savings';
      case AccountType.creditCard:
        return 'Credit Card';
      case AccountType.cash:
        return 'Cash';
      case AccountType.investment:
        return 'Investment';
      case AccountType.debt:
        return 'Debt';
    }
  }
}
