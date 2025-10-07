import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/net_worth_snapshot.dart';
import '../services/database_service.dart';

enum NetWorthTimeframe { oneMonth, sixMonths, allTime }

class NetWorthHistoryScreen extends StatefulWidget {
  const NetWorthHistoryScreen({super.key});

  @override
  State<NetWorthHistoryScreen> createState() => _NetWorthHistoryScreenState();
}

class _NetWorthHistoryScreenState extends State<NetWorthHistoryScreen> {
  final DatabaseService _databaseService = DatabaseService();
  NetWorthTimeframe _selectedTimeframe = NetWorthTimeframe.allTime;
  List<NetWorthSnapshot> _snapshots = [];
  NetWorthStatistics? _statistics;
  bool _isLoading = true;
  String _currencySymbol = '₹';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // Debug database state
      print('🔍🔍🔍 CHECKING DATABASE STATE 🔍🔍🔍');
      await _databaseService.debugDatabaseState();

      // Generate historical snapshots if this is the first time
      print('🔄 Starting to generate historical snapshots...');
      await _databaseService.generateHistoricalSnapshots();
      print('✅ Historical snapshots generated');

      // Record today's snapshot
      print('🔄 Recording today\'s snapshot...');
      await _databaseService.recordNetWorthSnapshot();
      print('✅ Today\'s snapshot recorded');

      // Load statistics
      print('🔄 Loading statistics...');
      final stats = await _databaseService.getNetWorthStatistics();
      print('✅ Statistics loaded: ${stats.currentNetWorth}');

      // Load snapshots based on timeframe
      final now = DateTime.now();
      DateTime? startDate;

      switch (_selectedTimeframe) {
        case NetWorthTimeframe.oneMonth:
          startDate = DateTime(now.year, now.month - 1, now.day);
          break;
        case NetWorthTimeframe.sixMonths:
          startDate = DateTime(now.year, now.month - 6, now.day);
          break;
        case NetWorthTimeframe.allTime:
          startDate = null;
          break;
      }

      print('🔄 Loading snapshots for timeframe: $_selectedTimeframe');
      final snapshots = await _databaseService.getNetWorthSnapshots(
        startDate: startDate,
        endDate: now,
      );
      print('✅ Loaded ${snapshots.length} snapshots');

      setState(() {
        _statistics = stats;
        _snapshots = snapshots;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      print('❌ Error loading net worth data: $e');
      print('Stack trace: $stackTrace');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading net worth data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: const Text('Net Worth History'),
        backgroundColor: colorScheme.surface,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh data',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeframe filters
                    _buildTimeframeFilters(colorScheme),

                    // Main chart
                    _buildNetWorthChart(colorScheme, textTheme),

                    const SizedBox(height: 24),

                    // Key financial milestones
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        'Key Financial Milestones',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildMilestoneCards(colorScheme, textTheme),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTimeframeFilters(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildFilterChip('1M', NetWorthTimeframe.oneMonth, colorScheme),
          const SizedBox(width: 8),
          _buildFilterChip('6M', NetWorthTimeframe.sixMonths, colorScheme),
          const SizedBox(width: 8),
          _buildFilterChip('All Time', NetWorthTimeframe.allTime, colorScheme),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    NetWorthTimeframe timeframe,
    ColorScheme colorScheme,
  ) {
    final isSelected = _selectedTimeframe == timeframe;
    return InkWell(
      onTap: () {
        setState(() => _selectedTimeframe = timeframe);
        _loadData();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(color: colorScheme.primary, width: 2)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? colorScheme.primary : colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildNetWorthChart(ColorScheme colorScheme, TextTheme textTheme) {
    if (_snapshots.isEmpty) {
      return Container(
        height: 300,
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.trending_up,
                size: 64,
                color: colorScheme.primary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'No data available yet',
                style: textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start tracking your finances to see your net worth growth',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  try {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Regenerating snapshots...'),
                      ),
                    );

                    // Clear existing snapshots (they were stored incorrectly)
                    await _databaseService.clearNetWorthSnapshots();

                    // Force upgrade to ensure table structure is correct
                    await _databaseService.forceUpgradeToV4();

                    // Reload data (will regenerate snapshots)
                    await _loadData();

                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Data regenerated successfully!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  } catch (e, stackTrace) {
                    print('Error regenerating: $e');
                    print('Stack trace: $stackTrace');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Clear & Regenerate Data'),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.surfaceContainerHighest,
                colorScheme.surfaceContainerHighest.withValues(alpha: 0.8),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Net Worth Over Time',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 250,
                child: LineChart(
                  _createChartData(colorScheme),
                  duration: const Duration(milliseconds: 250),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  LineChartData _createChartData(ColorScheme colorScheme) {
    if (_snapshots.isEmpty) {
      return LineChartData(lineBarsData: []);
    }

    // Find min and max values for better scaling
    double minY = _snapshots
        .map((s) => s.totalBalance)
        .reduce((a, b) => a < b ? a : b);
    double maxY = _snapshots
        .map((s) => s.totalBalance)
        .reduce((a, b) => a > b ? a : b);

    // Add padding to min/max
    final padding = (maxY - minY) * 0.1;
    minY = minY - padding;
    maxY = maxY + padding;

    // Ensure minY is not negative if all values are positive
    if (minY > 0 && _snapshots.every((s) => s.totalBalance >= 0)) {
      minY = 0;
    }

    final spots = _snapshots.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.totalBalance);
    }).toList();

    return LineChartData(
      minY: minY,
      maxY: maxY,
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: (maxY - minY) / 5,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: colorScheme.outline.withValues(alpha: 0.15),
            strokeWidth: 1,
            dashArray: [5, 5], // Dashed lines for elegance
          );
        },
      ),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 60,
            getTitlesWidget: (value, meta) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  _formatCurrency(value),
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 32,
            interval: _getBottomTitleInterval(),
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= _snapshots.length) {
                return const SizedBox.shrink();
              }

              final date = _snapshots[index].date;
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  DateFormat('MMM').format(date),
                  style: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            },
          ),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.4, // Smoother curves
          color: colorScheme.primary,
          barWidth: 4, // Slightly thicker line
          isStrokeCapRound: true, // Rounded line caps
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              // Highlight first and last dots
              final isEdge = index == 0 || index == spots.length - 1;
              return FlDotCirclePainter(
                radius: isEdge ? 6 : 4,
                color: colorScheme.primary,
                strokeWidth: isEdge ? 3 : 2,
                strokeColor: colorScheme.surface,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [
                colorScheme.primary.withValues(alpha: 0.35),
                colorScheme.primary.withValues(alpha: 0.20),
                colorScheme.primary.withValues(alpha: 0.08),
                colorScheme.primary.withValues(alpha: 0.0),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.0, 0.3, 0.7, 1.0],
            ),
          ),
          shadow: Shadow(
            color: colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ),
      ],
      lineTouchData: LineTouchData(
        enabled: true,
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => colorScheme.primaryContainer,
          tooltipPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          tooltipMargin: 8,
          getTooltipItems: (touchedSpots) {
            return touchedSpots.map((spot) {
              final index = spot.x.toInt();
              if (index < 0 || index >= _snapshots.length) {
                return null;
              }

              final snapshot = _snapshots[index];
              final dateStr = DateFormat('MMM dd, yyyy').format(snapshot.date);
              final balanceStr = _formatCurrency(snapshot.totalBalance);

              return LineTooltipItem(
                '$balanceStr\n',
                TextStyle(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                children: [
                  TextSpan(
                    text: dateStr,
                    style: TextStyle(
                      color: colorScheme.onPrimaryContainer.withValues(
                        alpha: 0.8,
                      ),
                      fontWeight: FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ],
              );
            }).toList();
          },
        ),
        touchCallback: (FlTouchEvent event, LineTouchResponse? response) {
          // Add haptic feedback on touch
          if (event is FlTapUpEvent && response?.lineBarSpots != null) {
            // You can add HapticFeedback here if desired
          }
        },
        handleBuiltInTouches: true,
      ),
    );
  }

  double _getBottomTitleInterval() {
    final count = _snapshots.length;
    if (count <= 7) return 1;
    if (count <= 30) return (count / 6).ceil().toDouble();
    if (count <= 180) return (count / 6).ceil().toDouble();
    return (count / 8).ceil().toDouble();
  }

  Widget _buildMilestoneCards(ColorScheme colorScheme, TextTheme textTheme) {
    if (_statistics == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMilestoneCard(
                  icon: Icons.arrow_upward,
                  iconColor: _statistics!.hasPositiveMonthlyGrowth
                      ? Colors.green
                      : Colors.red,
                  title: 'Growth this Month:',
                  value:
                      '${_statistics!.hasPositiveMonthlyGrowth ? '+' : ''}${_formatCurrency(_statistics!.growthThisMonth)} (${_statistics!.growthPercentageThisMonth.toStringAsFixed(1)}%)',
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMilestoneCard(
                  icon: Icons.star,
                  iconColor: Colors.amber,
                  title: 'All-Time High:',
                  value:
                      '${_formatCurrency(_statistics!.allTimeHigh)} (${DateFormat('MMM dd').format(_statistics!.allTimeHighDate)})',
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildMilestoneCard(
            icon: Icons.access_time,
            iconColor: colorScheme.primary,
            title: 'Average Monthly Growth:',
            value: '+${_formatCurrency(_statistics!.averageMonthlyGrowth)}',
            colorScheme: colorScheme,
            textTheme: textTheme,
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: iconColor),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    final absAmount = amount.abs();
    String formatted;

    if (absAmount >= 10000000) {
      // 1 crore or more
      formatted =
          '${_currencySymbol}${(amount / 10000000).toStringAsFixed(2)}Cr';
    } else if (absAmount >= 100000) {
      // 1 lakh or more
      formatted = '${_currencySymbol}${(amount / 100000).toStringAsFixed(2)}L';
    } else if (absAmount >= 1000) {
      formatted = '${_currencySymbol}${(amount / 1000).toStringAsFixed(1)}K';
    } else {
      formatted = '$_currencySymbol${amount.toStringAsFixed(0)}';
    }

    return formatted;
  }
}
