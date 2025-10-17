enum IncomeSource {
  salary,
  freelance,
  investment,
  sideBusiness,
  rental,
  dividends,
  interest,
  bonus,
  gifts,
  other,
}

class IncomeCategory {
  final IncomeSource source;
  final String displayName;
  final String iconName;
  final String description;

  const IncomeCategory({
    required this.source,
    required this.displayName,
    required this.iconName,
    required this.description,
  });

  static const Map<IncomeSource, IncomeCategory> categories = {
    IncomeSource.salary: IncomeCategory(
      source: IncomeSource.salary,
      displayName: 'Salary',
      iconName: 'work',
      description: 'Regular employment income',
    ),
    IncomeSource.freelance: IncomeCategory(
      source: IncomeSource.freelance,
      displayName: 'Freelance',
      iconName: 'laptop_mac',
      description: 'Freelance projects and gigs',
    ),
    IncomeSource.investment: IncomeCategory(
      source: IncomeSource.investment,
      displayName: 'Investments',
      iconName: 'trending_up',
      description: 'Stock market, crypto, etc.',
    ),
    IncomeSource.sideBusiness: IncomeCategory(
      source: IncomeSource.sideBusiness,
      displayName: 'Side Business',
      iconName: 'storefront',
      description: 'Income from side business',
    ),
    IncomeSource.rental: IncomeCategory(
      source: IncomeSource.rental,
      displayName: 'Rental Income',
      iconName: 'home',
      description: 'Property rental income',
    ),
    IncomeSource.dividends: IncomeCategory(
      source: IncomeSource.dividends,
      displayName: 'Dividends',
      iconName: 'attach_money',
      description: 'Dividend payments from stocks',
    ),
    IncomeSource.interest: IncomeCategory(
      source: IncomeSource.interest,
      displayName: 'Interest',
      iconName: 'account_balance',
      description: 'Interest from savings accounts',
    ),
    IncomeSource.bonus: IncomeCategory(
      source: IncomeSource.bonus,
      displayName: 'Bonus',
      iconName: 'card_giftcard',
      description: 'Work bonus or commission',
    ),
    IncomeSource.gifts: IncomeCategory(
      source: IncomeSource.gifts,
      displayName: 'Gifts',
      iconName: 'redeem',
      description: 'Monetary gifts received',
    ),
    IncomeSource.other: IncomeCategory(
      source: IncomeSource.other,
      displayName: 'Other Income',
      iconName: 'more_horiz',
      description: 'Other sources of income',
    ),
  };

  static IncomeCategory fromString(String source) {
    try {
      final incomeSource = IncomeSource.values.firstWhere(
        (e) => e.name.toLowerCase() == source.toLowerCase(),
        orElse: () => IncomeSource.other,
      );
      return categories[incomeSource]!;
    } catch (e) {
      return categories[IncomeSource.other]!;
    }
  }

  static List<IncomeCategory> getAllCategories() {
    return categories.values.toList();
  }
}

class IncomeStreamAnalysis {
  final Map<IncomeSource, double> incomeBySource;
  final double totalIncome;
  final int numberOfStreams;
  final IncomeSource primarySource;
  final double primarySourcePercentage;

  const IncomeStreamAnalysis({
    required this.incomeBySource,
    required this.totalIncome,
    required this.numberOfStreams,
    required this.primarySource,
    required this.primarySourcePercentage,
  });

  bool get hasMultipleStreams => numberOfStreams > 1;
  bool get isOverReliant => primarySourcePercentage > 80;
  bool get isDiversified =>
      numberOfStreams >= 3 && primarySourcePercentage < 60;

  String get diversificationStatus {
    if (numberOfStreams == 1) {
      return 'Single income stream - Consider diversifying';
    } else if (isOverReliant) {
      return 'Over-reliant on one source - ${primarySourcePercentage.toStringAsFixed(0)}% from ${primarySource.name}';
    } else if (isDiversified) {
      return 'Well diversified - Great job!';
    } else {
      return 'Moderately diversified - $numberOfStreams streams';
    }
  }
}
