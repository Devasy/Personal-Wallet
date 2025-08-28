import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_utils.dart';

class EnhancedDateSeparator extends StatefulWidget {
  final DateTime date;
  final double? totalAmount;
  final int transactionCount;

  const EnhancedDateSeparator({
    super.key, 
    required this.date, 
    this.totalAmount,
    this.transactionCount = 0,
  });

  @override
  State<EnhancedDateSeparator> createState() => _EnhancedDateSeparatorState();
}

class _EnhancedDateSeparatorState extends State<EnhancedDateSeparator>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _slideAnimation = Tween<double>(
      begin: -50.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    ));
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_slideAnimation.value, 0),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: _buildEnhancedSeparator(context),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedSeparator(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 4),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                  Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getDateIcon(),
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatDate(widget.date),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (widget.transactionCount > 0)
                        Text(
                          '${widget.transactionCount} ${widget.transactionCount == 1 ? 'transaction' : 'transactions'}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.totalAmount != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppUtils.getAmountColor(widget.totalAmount!, widget.totalAmount! < 0).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppUtils.getAmountColor(widget.totalAmount!, widget.totalAmount! < 0).withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          widget.totalAmount! >= 0 ? 'Income' : 'Expense',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppUtils.getAmountColor(widget.totalAmount!, widget.totalAmount! < 0),
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          AppUtils.formatCurrencyWithProvider(context, widget.totalAmount!),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppUtils.getAmountColor(widget.totalAmount!, widget.totalAmount! < 0),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.transparent,
                  Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDateIcon() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(widget.date.year, widget.date.month, widget.date.day);

    if (dateOnly == today) {
      return Icons.today_rounded;
    } else if (dateOnly == yesterday) {
      return Icons.calendar_today_rounded;
    } else if (dateOnly.isAfter(today.subtract(const Duration(days: 7)))) {
      return Icons.calendar_month_rounded;
    } else {
      return Icons.history_rounded;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else if (dateOnly.isAfter(today.subtract(const Duration(days: 7)))) {
      // Within the last week, show day name
      return DateFormat('EEEE').format(date);
    } else if (dateOnly.year == now.year) {
      // Same year, show month and day
      return DateFormat('MMM d').format(date);
    } else {
      // Different year, show full date
      return DateFormat('MMM d, yyyy').format(date);
    }
  }
}
