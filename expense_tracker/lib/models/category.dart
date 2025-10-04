class CategoryItem {
  final String name;
  final String iconName;
  final String? parentCategory;

  const CategoryItem({
    required this.name,
    required this.iconName,
    this.parentCategory,
  });

  @override
  String toString() => name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryItem &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          parentCategory == other.parentCategory;

  @override
  int get hashCode => name.hashCode ^ parentCategory.hashCode;
}

class PredefinedCategories {
  static const Map<String, List<CategoryItem>> all = {
    'Food': [
      CategoryItem(
        name: 'Groceries',
        iconName: 'local_grocery_store',
        parentCategory: 'Food',
      ),
      CategoryItem(
        name: 'Restaurants',
        iconName: 'restaurant',
        parentCategory: 'Food',
      ),
      CategoryItem(
        name: 'Fast Food',
        iconName: 'fastfood',
        parentCategory: 'Food',
      ),
      CategoryItem(
        name: 'Coffee/Tea',
        iconName: 'local_cafe',
        parentCategory: 'Food',
      ),
    ],
    'Transportation': [
      CategoryItem(
        name: 'Fuel',
        iconName: 'local_gas_station',
        parentCategory: 'Transportation',
      ),
      CategoryItem(
        name: 'Public Transport',
        iconName: 'train',
        parentCategory: 'Transportation',
      ),
      CategoryItem(
        name: 'Taxi/Rideshare',
        iconName: 'local_taxi',
        parentCategory: 'Transportation',
      ),
      CategoryItem(
        name: 'Parking',
        iconName: 'local_parking',
        parentCategory: 'Transportation',
      ),
      CategoryItem(
        name: 'Vehicle Maintenance',
        iconName: 'build',
        parentCategory: 'Transportation',
      ),
    ],
    'Travel': [
      CategoryItem(
        name: 'Flights',
        iconName: 'flight',
        parentCategory: 'Travel',
      ),
      CategoryItem(name: 'Hotels', iconName: 'hotel', parentCategory: 'Travel'),
      CategoryItem(
        name: 'Activities',
        iconName: 'attractions',
        parentCategory: 'Travel',
      ),
      CategoryItem(
        name: 'Travel Insurance',
        iconName: 'security',
        parentCategory: 'Travel',
      ),
    ],
    'Daily': [
      CategoryItem(
        name: 'Personal Care',
        iconName: 'face',
        parentCategory: 'Daily',
      ),
      CategoryItem(
        name: 'Clothing',
        iconName: 'checkroom',
        parentCategory: 'Daily',
      ),
      CategoryItem(
        name: 'Household Items',
        iconName: 'home',
        parentCategory: 'Daily',
      ),
      CategoryItem(
        name: 'Utilities',
        iconName: 'electrical_services',
        parentCategory: 'Daily',
      ),
    ],
    'Assets Expenses': [
      CategoryItem(
        name: 'Property Maintenance',
        iconName: 'home_repair_service',
        parentCategory: 'Assets Expenses',
      ),
      CategoryItem(
        name: 'Insurance',
        iconName: 'security',
        parentCategory: 'Assets Expenses',
      ),
      CategoryItem(
        name: 'Taxes',
        iconName: 'account_balance',
        parentCategory: 'Assets Expenses',
      ),
      CategoryItem(
        name: 'Investment Fees',
        iconName: 'trending_up',
        parentCategory: 'Assets Expenses',
      ),
    ],
    'Miscellaneous': [
      CategoryItem(
        name: 'Entertainment',
        iconName: 'movie',
        parentCategory: 'Miscellaneous',
      ),
      CategoryItem(
        name: 'Health/Medical',
        iconName: 'medical_services',
        parentCategory: 'Miscellaneous',
      ),
      CategoryItem(
        name: 'Education',
        iconName: 'school',
        parentCategory: 'Miscellaneous',
      ),
      CategoryItem(
        name: 'Gifts',
        iconName: 'card_giftcard',
        parentCategory: 'Miscellaneous',
      ),
      CategoryItem(
        name: 'Charity',
        iconName: 'volunteer_activism',
        parentCategory: 'Miscellaneous',
      ),
      CategoryItem(
        name: 'Other',
        iconName: 'category',
        parentCategory: 'Miscellaneous',
      ),
    ],
    'Income': [
      CategoryItem(name: 'Salary', iconName: 'work', parentCategory: 'Income'),
      CategoryItem(
        name: 'Freelance',
        iconName: 'laptop',
        parentCategory: 'Income',
      ),
      CategoryItem(
        name: 'Investment Returns',
        iconName: 'trending_up',
        parentCategory: 'Income',
      ),
      CategoryItem(
        name: 'Business',
        iconName: 'business',
        parentCategory: 'Income',
      ),
      CategoryItem(
        name: 'Gifts',
        iconName: 'card_giftcard',
        parentCategory: 'Income',
      ),
      CategoryItem(
        name: 'Other Income',
        iconName: 'monetization_on',
        parentCategory: 'Income',
      ),
    ],
  };

  static List<CategoryItem> getAllCategories() {
    final List<CategoryItem> allCategories = [];
    for (final categoryList in all.values) {
      allCategories.addAll(categoryList);
    }
    return allCategories;
  }

  static List<CategoryItem> getCategoriesForType(bool isExpense) {
    if (isExpense) {
      final List<CategoryItem> expenseCategories = [];
      for (final entry in all.entries) {
        if (entry.key != 'Income') {
          expenseCategories.addAll(entry.value);
        }
      }
      return expenseCategories;
    } else {
      return all['Income'] ?? [];
    }
  }

  static CategoryItem? findCategory(String categoryName) {
    try {
      return getAllCategories().firstWhere((cat) => cat.name == categoryName);
    } catch (e) {
      return null;
    }
  }
}
