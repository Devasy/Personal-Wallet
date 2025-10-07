class Budget {
  final String id;
  final String category;
  final double monthlyLimit;
  final int year;
  final int month;
  final DateTime createdAt;
  final bool isActive;

  const Budget({
    required this.id,
    required this.category,
    required this.monthlyLimit,
    required this.year,
    required this.month,
    required this.createdAt,
    this.isActive = true,
  });

  Budget copyWith({
    String? id,
    String? category,
    double? monthlyLimit,
    int? year,
    int? month,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Budget(
      id: id ?? this.id,
      category: category ?? this.category,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      year: year ?? this.year,
      month: month ?? this.month,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'monthly_limit': monthlyLimit,
      'year': year,
      'month': month,
      'created_at': createdAt.millisecondsSinceEpoch,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'],
      category: map['category'],
      monthlyLimit: map['monthly_limit'].toDouble(),
      year: map['year'],
      month: map['month'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
      isActive: map['is_active'] == 1,
    );
  }

  @override
  String toString() {
    return 'Budget{id: $id, category: $category, monthlyLimit: $monthlyLimit, year: $year, month: $month}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Budget &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          category == other.category &&
          year == other.year &&
          month == other.month;

  @override
  int get hashCode =>
      id.hashCode ^ category.hashCode ^ year.hashCode ^ month.hashCode;
}

class BudgetProgress {
  final Budget budget;
  final double spent;
  final double remaining;
  final double percentageUsed;
  final int daysLeftInMonth;

  const BudgetProgress({
    required this.budget,
    required this.spent,
    required this.remaining,
    required this.percentageUsed,
    required this.daysLeftInMonth,
  });

  bool get isOverBudget => spent > budget.monthlyLimit;
  bool get isWarning => percentageUsed >= 80 && !isOverBudget;
  bool get isOnTrack => percentageUsed < 80;
}
