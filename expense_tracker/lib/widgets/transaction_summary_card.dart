import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';

class TransactionSummaryCard extends StatefulWidget {
  final List<Transaction> transactions;
  final List<Transaction> selectedTransactions;
  final bool isLoading;

  const TransactionSummaryCard({
    super.key,
    required this.transactions,
    this.selectedTransactions = const [],
    this.isLoading = false,
  });

  @override
  State<TransactionSummaryCard> createState() => _TransactionSummaryCardState();
}

class _TransactionSummaryCardState extends State<TransactionSummaryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return _buildEnhancedLoadingSkeleton(context);
    }

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: _buildEnhancedCard(context),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedCard(BuildContext context) {
    final totalAmount = widget.transactions.fold<double>(
      0,
      (sum, transaction) =>
          sum +
          (transaction.isDebit
              ? -transaction.convertedAmount
              : transaction.convertedAmount),
    );

    final selectedAmount = widget.selectedTransactions.fold<double>(
      0,
      (sum, transaction) =>
          sum +
          (transaction.isDebit
              ? -transaction.convertedAmount
              : transaction.convertedAmount),
    );

    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          if (widget.selectedTransactions.isNotEmpty) ...[
                            TextSpan(
                              text: '${widget.selectedTransactions.length}',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            TextSpan(
                              text: ' / ',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                          TextSpan(
                            text: '${widget.transactions.length}',
                            style: widget.selectedTransactions.isNotEmpty
                                ? Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  )
                                : Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text:
                                ' ${_getTransactionText(context, widget.transactions.length)}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Total Amount',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (widget.selectedTransactions.isNotEmpty) ...[
                    Text(
                      AppUtils.formatCurrencyWithProvider(context, selectedAmount),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppUtils.getAmountColor(
                          selectedAmount,
                          selectedAmount < 0,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '/ ${AppUtils.formatCurrencyWithProvider(context, totalAmount)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ] else ...[
                    Text(
                      AppUtils.formatCurrencyWithProvider(context, totalAmount),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppUtils.getAmountColor(
                          totalAmount,
                          totalAmount < 0,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedLoadingSkeleton(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 80,
                    height: 18,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 60,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
              Container(
                width: 100,
                height: 24,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTransactionText(BuildContext context, int count) {
    if (count == 0) return 'transactions';
    if (count == 1) return 'transaction';
    return 'transactions';
  }
}
