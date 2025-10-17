import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/budget_provider.dart';
import '../providers/gamification_provider.dart';
import '../models/budget.dart';
import '../utils/app_utils.dart';

class BudgetsTab extends StatefulWidget {
  const BudgetsTab({super.key});

  @override
  State<BudgetsTab> createState() => _BudgetsTabState();
}

class _BudgetsTabState extends State<BudgetsTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
    await budgetProvider.loadBudgets();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Consumer<BudgetProvider>(
      builder: (context, budgetProvider, child) {
        if (budgetProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final budgetProgress = budgetProvider.budgetProgress;

        if (budgetProgress.isEmpty) {
          return _buildEmptyState();
        }

        return RefreshIndicator(
          onRefresh: () => budgetProvider.refreshBudgetProgress(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMonthlyOverview(budgetProgress),
              const SizedBox(height: 16),
              ...budgetProgress.map((progress) => _buildBudgetCard(progress)),
              const SizedBox(height: 16),
              _buildAddBudgetButton(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.savings, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No Budgets Yet',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              'Set monthly budgets for your spending categories to track your goals',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _showAddBudgetDialog,
              icon: const Icon(Icons.add),
              label: const Text('Create Your First Budget'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyOverview(List<BudgetProgress> budgetProgress) {
    final totalBudget = budgetProgress.fold<double>(
      0,
      (sum, progress) => sum + progress.budget.monthlyLimit,
    );
    final totalSpent = budgetProgress.fold<double>(
      0,
      (sum, progress) => sum + progress.spent,
    );
    final totalRemaining = totalBudget - totalSpent;
    final overallPercentage = (totalSpent / totalBudget * 100).clamp(0, 100);

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'This Month\'s Budgets',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildOverviewItem(
                  'Total Budget',
                  AppUtils.formatCurrency(totalBudget),
                  Colors.blue,
                ),
                _buildOverviewItem(
                  'Spent',
                  AppUtils.formatCurrency(totalSpent),
                  overallPercentage > 80 ? Colors.red : Colors.orange,
                ),
                _buildOverviewItem(
                  'Remaining',
                  AppUtils.formatCurrency(totalRemaining),
                  totalRemaining > 0 ? Colors.green : Colors.red,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: overallPercentage / 100,
                minHeight: 12,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  overallPercentage > 100
                      ? Colors.red
                      : overallPercentage > 80
                      ? Colors.orange
                      : Colors.green,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${overallPercentage.toStringAsFixed(1)}% of total budget used',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildBudgetCard(BudgetProgress progress) {
    final isOverBudget = progress.isOverBudget;
    final isWarning = progress.isWarning;

    Color statusColor;
    IconData statusIcon;
    String statusText;

    if (isOverBudget) {
      statusColor = Colors.red;
      statusIcon = Icons.error;
      statusText = 'Over budget!';
    } else if (isWarning) {
      statusColor = Colors.orange;
      statusIcon = Icons.warning;
      statusText = 'Getting close!';
    } else {
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
      statusText = 'On track';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    progress.budget.category,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(statusIcon, color: statusColor, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${AppUtils.formatCurrency(progress.spent)} / ${AppUtils.formatCurrency(progress.budget.monthlyLimit)}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                Text(
                  '${progress.daysLeftInMonth} days left',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (progress.percentageUsed / 100).clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${progress.percentageUsed.toStringAsFixed(1)}% used',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
                Text(
                  '${AppUtils.formatCurrency(progress.remaining.abs())} ${progress.remaining >= 0 ? "left" : "over"}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: progress.remaining >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => _showEditBudgetDialog(progress.budget),
                  icon: const Icon(Icons.edit, size: 16),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: () => _deleteBudget(progress.budget),
                  icon: const Icon(Icons.delete, size: 16),
                  label: const Text('Delete'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddBudgetButton() {
    return OutlinedButton.icon(
      onPressed: _showAddBudgetDialog,
      icon: const Icon(Icons.add),
      label: const Text('Add New Budget'),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
    );
  }

  Future<void> _showAddBudgetDialog() async {
    final categoryController = TextEditingController();
    final amountController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => _BudgetDialog(
        title: 'Create Budget',
        categoryController: categoryController,
        amountController: amountController,
        onSave: (category, amount) async {
          final now = DateTime.now();
          final budget = Budget(
            id: const Uuid().v4(),
            category: category,
            monthlyLimit: amount,
            year: now.year,
            month: now.month,
            createdAt: now,
          );

          final budgetProvider = Provider.of<BudgetProvider>(
            context,
            listen: false,
          );
          await budgetProvider.addBudget(budget);

          // Award gamification points
          if (!context.mounted) return;
          final gamificationProvider = Provider.of<GamificationProvider>(
            context,
            listen: false,
          );
          await gamificationProvider.checkAndAwardPoints('add_budget');
        },
      ),
    );
  }

  Future<void> _showEditBudgetDialog(Budget budget) async {
    final categoryController = TextEditingController(text: budget.category);
    final amountController = TextEditingController(
      text: budget.monthlyLimit.toStringAsFixed(0),
    );

    await showDialog(
      context: context,
      builder: (context) => _BudgetDialog(
        title: 'Edit Budget',
        categoryController: categoryController,
        amountController: amountController,
        onSave: (category, amount) async {
          final updated = budget.copyWith(
            category: category,
            monthlyLimit: amount,
          );

          final budgetProvider = Provider.of<BudgetProvider>(
            context,
            listen: false,
          );
          await budgetProvider.updateBudget(updated);
        },
      ),
    );
  }

  Future<void> _deleteBudget(Budget budget) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Budget'),
        content: Text(
          'Are you sure you want to delete the budget for ${budget.category}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      final budgetProvider = Provider.of<BudgetProvider>(
        context,
        listen: false,
      );
      await budgetProvider.deleteBudget(budget.id);
    }
  }
}

class _BudgetDialog extends StatefulWidget {
  final String title;
  final TextEditingController categoryController;
  final TextEditingController amountController;
  final Function(String category, double amount) onSave;

  const _BudgetDialog({
    required this.title,
    required this.categoryController,
    required this.amountController,
    required this.onSave,
  });

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: widget.categoryController,
              decoration: const InputDecoration(
                labelText: 'Category',
                hintText: 'e.g., Food, Transportation',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a category';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: widget.amountController,
              decoration: const InputDecoration(
                labelText: 'Monthly Limit',
                prefixText: '\$ ',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an amount';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final category = widget.categoryController.text;
              final amount = double.parse(widget.amountController.text);
              widget.onSave(category, amount);
              Navigator.pop(context);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
