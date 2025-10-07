import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/app_utils.dart';
import '../widgets/csv_export_widget.dart';
import '../widgets/budgets_tab.dart';

enum TimePeriod { oneMonth, sixMonths, ytd, max }

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with TickerProviderStateMixin {
  TabController? _tabController;
  Map<String, double> _categoryData = {};
  Map<String, double> _forWhomData = {};
  Map<String, double> _monthlyTrends = {};
  bool _isLoading = true;
  TimePeriod _selectedPeriod = TimePeriod.oneMonth;

  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutBack,
    );
    _loadAnalyticsData();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadAnalyticsData() async {
    setState(() => _isLoading = true);

    final transactionProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );

    try {
      final (startDate, endDate) = _getDateRangeForPeriod(_selectedPeriod);

      final categoryData = await transactionProvider.getCategoryBreakdown(
        startDate: startDate,
        endDate: endDate,
      );
      final forWhomData = await transactionProvider.getForWhomBreakdown(
        startDate: startDate,
        endDate: endDate,
      );
      final monthlyData = await transactionProvider.getMonthlyTrends();

      if (mounted) {
        setState(() {
          _categoryData = categoryData;
          _forWhomData = forWhomData;
          _monthlyTrends = monthlyData;
          _isLoading = false;
        });
        if (!_animationController.isCompleted && mounted) {
          _animationController.forward();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  (DateTime?, DateTime?) _getDateRangeForPeriod(TimePeriod period) {
    final now = DateTime.now();
    switch (period) {
      case TimePeriod.oneMonth:
        return (now.subtract(const Duration(days: 30)), now);
      case TimePeriod.sixMonths:
        return (DateTime(now.year, now.month - 6, now.day), now);
      case TimePeriod.ytd:
        return (DateTime(now.year, 1, 1), now);
      case TimePeriod.max:
        return (null, null);
    }
  }

  String _getPeriodDisplayName(TimePeriod period) {
    switch (period) {
      case TimePeriod.oneMonth:
        return '1 Month';
      case TimePeriod.sixMonths:
        return '6 Months';
      case TimePeriod.ytd:
        return 'YTD';
      case TimePeriod.max:
        return 'All Time';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Export Analytics Data',
            onPressed: () => _showExportDialog(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController!,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.pie_chart), text: 'Categories'),
            Tab(icon: Icon(Icons.people), text: 'For Whom'),
            Tab(icon: Icon(Icons.trending_up), text: 'Trends'),
            Tab(icon: Icon(Icons.account_balance), text: 'Accounts'),
            Tab(icon: Icon(Icons.savings), text: 'Budgets'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController!,
              children: [
                _buildCategoryAnalytics(),
                _buildForWhomAnalytics(),
                _buildTrendsAnalytics(),
                _buildAccountAnalytics(),
                _buildBudgetsTab(),
              ],
            ),
    );
  }

  Widget _buildCategoryAnalytics() {
    if (_categoryData.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.pie_chart_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No transaction data yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Add some transactions to see analytics',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAnalyticsData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Time Period Selector
            _buildTimePeriodSelector(),
            const SizedBox(height: 16),

            // Animated Pie Chart
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _animation.value,
                  child: Card(
                    elevation: 8,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.pie_chart,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Spending by Category',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 300,
                            child: PieChart(
                              PieChartData(
                                sections: _buildAnimatedPieChartSections(),
                                centerSpaceRadius: 60,
                                sectionsSpace: 2,
                                startDegreeOffset: -90,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // Animated Category List
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, 50 * (1 - _animation.value)),
                  child: Opacity(
                    opacity: _animation.value.clamp(0.0, 1.0),
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.list,
                                  color: Theme.of(context).primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Category Breakdown',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ..._categoryData.entries.map(
                              (entry) => _buildAnimatedCategoryItem(
                                entry.key,
                                entry.value,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePeriodSelector() {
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
                  Icons.date_range,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Time Period',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: TimePeriod.values.map((period) {
                final isSelected = _selectedPeriod == period;
                return FilterChip(
                  label: Text(_getPeriodDisplayName(period)),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected && mounted) {
                      setState(() {
                        _selectedPeriod = period;
                      });
                      if (!_animationController.isAnimating) {
                        _animationController.reset();
                      }
                      _loadAnalyticsData().then((_) {
                        if (mounted && !_animationController.isCompleted) {
                          _animationController.forward();
                        }
                      });
                    }
                  },
                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                  checkmarkColor: Theme.of(context).colorScheme.primary,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? Theme.of(context).colorScheme.onPrimaryContainer
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForWhomAnalytics() {
    if (_forWhomData.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              'No spending data by person yet',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Add "For Whom" information to see this analysis',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAnalyticsData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Time Period Selector
            _buildTimePeriodSelector(),
            const SizedBox(height: 16),

            // Animated Donut Chart for For Whom
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _animation.value,
                  child: Card(
                    elevation: 8,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.people,
                                color: Theme.of(context).colorScheme.secondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Spending by Person',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 300,
                            child: PieChart(
                              PieChartData(
                                sections: _buildForWhomPieChartSections(),
                                centerSpaceRadius: 80,
                                sectionsSpace: 3,
                                startDegreeOffset: -90,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // For Whom breakdown list
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, 50 * (1 - _animation.value)),
                  child: Opacity(
                    opacity: _animation.value.clamp(0.0, 1.0),
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.list_alt,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.secondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Spending Breakdown by Person',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ..._forWhomData.entries.map(
                              (entry) => _buildAnimatedForWhomItem(
                                entry.key,
                                entry.value,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendsAnalytics() {
    return RefreshIndicator(
      onRefresh: _loadAnalyticsData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Time Period Selector
            _buildTimePeriodSelector(),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Monthly Trends',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 300,
                      child: _monthlyTrends.isEmpty
                          ? const Center(child: Text('No data available'))
                          : BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                barTouchData: BarTouchData(enabled: true),
                                titlesData: FlTitlesData(
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          AppUtils.formatCurrency(value),
                                          style: const TextStyle(fontSize: 10),
                                        );
                                      },
                                    ),
                                  ),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        final months = _monthlyTrends.keys
                                            .toList();
                                        if (value.toInt() < months.length) {
                                          return Text(
                                            months[value.toInt()],
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
                                          );
                                        }
                                        return const Text('');
                                      },
                                    ),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                barGroups: _buildBarChartGroups(),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountAnalytics() {
    return Consumer<AccountProvider>(
      builder: (context, accountProvider, child) {
        final accounts = accountProvider.accounts;

        if (accounts.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.account_balance_wallet,
                  size: 64,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  'No accounts found',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: _loadAnalyticsData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Time Period Selector
                _buildTimePeriodSelector(),
                const SizedBox(height: 16),

                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: accounts.length,
                  itemBuilder: (context, index) {
                    final account = accounts[index];
                    final percentage = accountProvider.totalBalance > 0
                        ? (account.balance / accountProvider.totalBalance * 100)
                        : 0.0;

                    return Card(
                      child: ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(account.color),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            AppUtils.getAccountTypeIcon(account.type.name),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        title: Text(account.name),
                        subtitle: Text(
                          '${percentage.toStringAsFixed(1)}% of total balance',
                        ),
                        trailing: Text(
                          AppUtils.formatCurrency(account.balance),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppUtils.getAmountColor(
                              account.balance,
                              false,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<BarChartGroupData> _buildBarChartGroups() {
    return _monthlyTrends.entries.toList().asMap().entries.map((entry) {
      final index = entry.key;
      final monthEntry = entry.value;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: monthEntry.value,
            color: Theme.of(context).colorScheme.primary,
            width: 20,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }

  Widget _buildAnimatedCategoryItem(String category, double amount) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Transform.translate(
            offset: Offset(50 * (1 - _animation.value), 0),
            child: Opacity(
              opacity: _animation.value.clamp(0.0, 1.0),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: _getCategoryColor(category),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${(amount / _categoryData.values.fold(0.0, (sum, value) => sum + value) * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<PieChartSectionData> _buildForWhomPieChartSections() {
    final colors = [
      const Color(0xffFF6384),
      const Color(0xff36A2EB),
      const Color(0xffFFCE56),
      const Color(0xff4BC0C0),
      const Color(0xff9966FF),
      const Color(0xffFF9F40),
      const Color(0xffFF6384),
      const Color(0xffC9CBCF),
    ];

    return _forWhomData.entries.map((entry) {
      final index = _forWhomData.keys.toList().indexOf(entry.key);
      final percentage =
          entry.value / _forWhomData.values.reduce((a, b) => a + b) * 100;

      return PieChartSectionData(
        color: colors[index % colors.length],
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 60 + (20 * _animation.value),
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        badgeWidget: percentage > 5
            ? Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.key,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        badgePositionPercentageOffset: 1.3,
      );
    }).toList();
  }

  Widget _buildAnimatedForWhomItem(String person, double amount) {
    final totalForWhomSpending = _forWhomData.values.reduce((a, b) => a + b);

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Transform.translate(
            offset: Offset(50 * (1 - _animation.value), 0),
            child: Opacity(
              opacity: _animation.value.clamp(0.0, 1.0),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: _getPersonColor(person),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          person,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${(amount / totalForWhomSpending * 100).toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '₹${amount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getPersonColor(String person) {
    final colors = [
      const Color(0xffFF6384),
      const Color(0xff36A2EB),
      const Color(0xffFFCE56),
      const Color(0xff4BC0C0),
      const Color(0xff9966FF),
      const Color(0xffFF9F40),
      const Color(0xffFF6384),
      const Color(0xffC9CBCF),
    ];

    final index = person.hashCode % colors.length;
    return colors[index.abs()];
  }

  List<PieChartSectionData> _buildAnimatedPieChartSections() {
    final colors = [
      const Color(0xff0293ee),
      const Color(0xfff8b250),
      const Color(0xff845bef),
      const Color(0xff13d38e),
      const Color(0xffff6384),
      const Color(0xff36a2eb),
      const Color(0xffffce56),
      const Color(0xff4bc0c0),
    ];

    return _categoryData.entries.map((entry) {
      final index = _categoryData.keys.toList().indexOf(entry.key);
      final percentage =
          entry.value /
          _categoryData.values.fold(0.0, (sum, value) => sum + value) *
          100;

      return PieChartSectionData(
        color: colors[index % colors.length],
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 60 + (20 * _animation.value),
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        badgeWidget: percentage > 5
            ? Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  entry.key,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            : null,
        badgePositionPercentageOffset: 1.3,
      );
    }).toList();
  }

  Color _getCategoryColor(String category) {
    final colors = [
      const Color(0xff0293ee),
      const Color(0xfff8b250),
      const Color(0xff845bef),
      const Color(0xff13d38e),
      const Color(0xffff6384),
      const Color(0xff36a2eb),
      const Color(0xffffce56),
      const Color(0xff4bc0c0),
    ];

    final index = category.hashCode % colors.length;
    return colors[index.abs()];
  }

  Widget _buildBudgetsTab() {
    return const BudgetsTab();
  }

  void _showExportDialog() {
    showDialog(context: context, builder: (context) => const CSVExportWidget());
  }
}
