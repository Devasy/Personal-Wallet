import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/database_service.dart';

/// Income diversification tip card
/// Shows educational content about multiple income streams
/// Only displays when user has a single income source
class IncomeTipCard extends StatefulWidget {
  const IncomeTipCard({super.key});

  @override
  State<IncomeTipCard> createState() => _IncomeTipCardState();
}

class _IncomeTipCardState extends State<IncomeTipCard> {
  bool _isDismissed = false;
  bool _shouldShow = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkIfShouldShow();
  }

  Future<void> _checkIfShouldShow() async {
    // Check if user has dismissed this tip
    final prefs = await SharedPreferences.getInstance();
    final dismissedUntil = prefs.getInt('income_tip_dismissed_until') ?? 0;
    final now = DateTime.now().millisecondsSinceEpoch;

    if (dismissedUntil > now) {
      setState(() {
        _isDismissed = true;
        _isLoading = false;
      });
      return;
    }

    // Check if user has multiple income streams
    if (mounted) {
      final databaseService = Provider.of<DatabaseService>(
        context,
        listen: false,
      );
      final incomeBySource = await databaseService.getIncomeBySource();

      // Show tip if user has only one income source or no income at all
      final shouldShow = incomeBySource.isEmpty || incomeBySource.length == 1;

      setState(() {
        _shouldShow = shouldShow && !_isDismissed;
        _isLoading = false;
      });
    }
  }

  Future<void> _dismissTip({bool permanent = false}) async {
    final prefs = await SharedPreferences.getInstance();

    if (permanent) {
      // Dismiss permanently (1 year)
      final oneYearFromNow = DateTime.now().add(const Duration(days: 365));
      await prefs.setInt(
        'income_tip_dismissed_until',
        oneYearFromNow.millisecondsSinceEpoch,
      );
    } else {
      // Dismiss for 30 days
      final thirtyDaysFromNow = DateTime.now().add(const Duration(days: 30));
      await prefs.setInt(
        'income_tip_dismissed_until',
        thirtyDaysFromNow.millisecondsSinceEpoch,
      );
    }

    setState(() {
      _isDismissed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _isDismissed || !_shouldShow) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.lightbulb,
                    color: Colors.blue[700],
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '💡 Pro Tip',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[900],
                                ),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              size: 20,
                              color: Colors.blue[700],
                            ),
                            onPressed: () => _showDismissOptions(),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Financial experts suggest creating multiple income streams. '
                        'Having diverse sources of income can provide financial stability and security.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.blue[900],
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Examples of additional income streams:',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[900],
                        ),
                      ),
                      const SizedBox(height: 6),
                      _buildIncomeExample(
                        context,
                        Icons.laptop_mac,
                        'Freelance projects',
                      ),
                      _buildIncomeExample(
                        context,
                        Icons.trending_up,
                        'Investment returns',
                      ),
                      _buildIncomeExample(
                        context,
                        Icons.storefront,
                        'Side business',
                      ),
                      _buildIncomeExample(context, Icons.home, 'Rental income'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _dismissTip(permanent: false),
                  child: const Text('Maybe Later'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to add income transaction
                    Navigator.pushNamed(
                      context,
                      '/add_transaction',
                      arguments: {'isIncome': true},
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Income'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[700],
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeExample(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.blue[700]),
          const SizedBox(width: 6),
          Text(
            text,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: Colors.blue[800]),
          ),
        ],
      ),
    );
  }

  void _showDismissOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dismiss Income Tip'),
        content: const Text('How long would you like to hide this tip?'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _dismissTip(permanent: false);
            },
            child: const Text('30 Days'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _dismissTip(permanent: true);
            },
            child: const Text('Don\'t Show Again'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
