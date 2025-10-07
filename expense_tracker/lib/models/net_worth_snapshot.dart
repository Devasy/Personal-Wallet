class NetWorthSnapshot {
  final String id;
  final double totalBalance;
  final DateTime date;
  final Map<String, double>? accountBreakdown;

  NetWorthSnapshot({
    required this.id,
    required this.totalBalance,
    required this.date,
    this.accountBreakdown,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'total_balance': totalBalance,
      'date': date.millisecondsSinceEpoch,
      'account_breakdown': accountBreakdown?.toString(),
    };
  }

  factory NetWorthSnapshot.fromMap(Map<String, dynamic> map) {
    return NetWorthSnapshot(
      id: map['id'] as String,
      totalBalance: (map['total_balance'] as num).toDouble(),
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      accountBreakdown: null, // Can be enhanced later
    );
  }

  NetWorthSnapshot copyWith({
    String? id,
    double? totalBalance,
    DateTime? date,
    Map<String, double>? accountBreakdown,
  }) {
    return NetWorthSnapshot(
      id: id ?? this.id,
      totalBalance: totalBalance ?? this.totalBalance,
      date: date ?? this.date,
      accountBreakdown: accountBreakdown ?? this.accountBreakdown,
    );
  }
}

class NetWorthStatistics {
  final double currentNetWorth;
  final double allTimeHigh;
  final DateTime allTimeHighDate;
  final double growthThisMonth;
  final double growthPercentageThisMonth;
  final double averageMonthlyGrowth;
  final double growthThisYear;
  final double growthPercentageThisYear;

  NetWorthStatistics({
    required this.currentNetWorth,
    required this.allTimeHigh,
    required this.allTimeHighDate,
    required this.growthThisMonth,
    required this.growthPercentageThisMonth,
    required this.averageMonthlyGrowth,
    required this.growthThisYear,
    required this.growthPercentageThisYear,
  });

  bool get isAtAllTimeHigh => currentNetWorth >= allTimeHigh;
  bool get hasPositiveMonthlyGrowth => growthThisMonth > 0;
  bool get hasPositiveYearlyGrowth => growthThisYear > 0;
}
