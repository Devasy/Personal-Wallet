import 'package:flutter/foundation.dart';
import '../models/budget.dart';
import '../services/database_service.dart';

class BudgetProvider with ChangeNotifier {
  final DatabaseService _databaseService;
  List<Budget> _budgets = [];
  List<BudgetProgress> _budgetProgress = [];
  bool _isLoading = false;
  String? _error;

  BudgetProvider(this._databaseService);

  List<Budget> get budgets => _budgets;
  List<BudgetProgress> get budgetProgress => _budgetProgress;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadBudgets() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _budgets = await _databaseService.getBudgets();
      await _calculateBudgetProgress();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load budgets: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _calculateBudgetProgress() async {
    final now = DateTime.now();
    final currentMonth = now.month;
    final currentYear = now.year;

    final List<BudgetProgress> progress = [];

    for (final budget in _budgets) {
      if (budget.year == currentYear &&
          budget.month == currentMonth &&
          budget.isActive) {
        final spent = await _databaseService.getCategorySpending(
          budget.category,
          DateTime(currentYear, currentMonth, 1),
          DateTime(currentYear, currentMonth + 1, 0),
        );

        final remaining = budget.monthlyLimit - spent;
        final percentageUsed = (spent / budget.monthlyLimit * 100).clamp(
          0.0,
          100.0,
        );
        final daysLeftInMonth =
            DateTime(currentYear, currentMonth + 1, 0).day - now.day;

        progress.add(
          BudgetProgress(
            budget: budget,
            spent: spent,
            remaining: remaining,
            percentageUsed: percentageUsed,
            daysLeftInMonth: daysLeftInMonth,
          ),
        );
      }
    }

    _budgetProgress = progress;
  }

  Future<void> addBudget(Budget budget) async {
    try {
      await _databaseService.insertBudget(budget);
      await loadBudgets();
    } catch (e) {
      _error = 'Failed to add budget: $e';
      notifyListeners();
    }
  }

  Future<void> updateBudget(Budget budget) async {
    try {
      await _databaseService.updateBudget(budget);
      await loadBudgets();
    } catch (e) {
      _error = 'Failed to update budget: $e';
      notifyListeners();
    }
  }

  Future<void> deleteBudget(String id) async {
    try {
      await _databaseService.deleteBudget(id);
      await loadBudgets();
    } catch (e) {
      _error = 'Failed to delete budget: $e';
      notifyListeners();
    }
  }

  Future<double> getSuggestedBudget(String category) async {
    try {
      final now = DateTime.now();
      final sixMonthsAgo = DateTime(now.year, now.month - 6, now.day);

      final averageSpending = await _databaseService.getAverageCategorySpending(
        category,
        sixMonthsAgo,
        now,
      );

      // Suggest 10% increase over average to encourage savings
      return averageSpending * 1.1;
    } catch (e) {
      return 0;
    }
  }

  List<BudgetProgress> getTopBudgets({int limit = 4}) {
    final sorted = List<BudgetProgress>.from(_budgetProgress)
      ..sort((a, b) => b.percentageUsed.compareTo(a.percentageUsed));
    return sorted.take(limit).toList();
  }

  Future<void> refreshBudgetProgress() async {
    await _calculateBudgetProgress();
    notifyListeners();
  }
}
