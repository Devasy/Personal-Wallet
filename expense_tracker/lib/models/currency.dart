class Currency {
  final String code;
  final String name;
  final String symbol;
  final double exchangeRate;
  final bool isPrimary;

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    this.exchangeRate = 1.0,
    this.isPrimary = false,
  });

  Currency copyWith({
    String? code,
    String? name,
    String? symbol,
    double? exchangeRate,
    bool? isPrimary,
  }) {
    return Currency(
      code: code ?? this.code,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      exchangeRate: exchangeRate ?? this.exchangeRate,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      'symbol': symbol,
      'exchange_rate': exchangeRate,
      'is_primary': isPrimary ? 1 : 0,
    };
  }

  factory Currency.fromMap(Map<String, dynamic> map) {
    return Currency(
      code: map['code'],
      name: map['name'],
      symbol: map['symbol'],
      exchangeRate: map['exchange_rate'].toDouble(),
      isPrimary: map['is_primary'] == 1,
    );
  }

  @override
  String toString() {
    return 'Currency{code: $code, name: $name, symbol: $symbol}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Currency &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;
}

// Predefined currencies
class SupportedCurrencies {
  static const List<Currency> all = [
    Currency(code: 'USD', name: 'US Dollar', symbol: '\$', isPrimary: true),
    Currency(code: 'EUR', name: 'Euro', symbol: '€'),
    Currency(code: 'GBP', name: 'British Pound', symbol: '£'),
    Currency(code: 'INR', name: 'Indian Rupee', symbol: '₹'),
    Currency(code: 'JPY', name: 'Japanese Yen', symbol: '¥'),
    Currency(code: 'CAD', name: 'Canadian Dollar', symbol: 'C\$'),
    Currency(code: 'AUD', name: 'Australian Dollar', symbol: 'A\$'),
    Currency(code: 'CNY', name: 'Chinese Yuan', symbol: '¥'),
    Currency(code: 'CHF', name: 'Swiss Franc', symbol: 'CHF'),
    Currency(code: 'SEK', name: 'Swedish Krona', symbol: 'kr'),
  ];

  static Currency get defaultCurrency => all.first;

  static Currency? findByCode(String code) {
    try {
      return all.firstWhere((currency) => currency.code == code);
    } catch (e) {
      return null;
    }
  }
}
