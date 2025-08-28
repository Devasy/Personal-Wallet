import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';

class EnhancedTransactionSummaryCard extends StatefulWidget {
  final List<Transaction> transactions;
  final List<Transaction> selectedTransactions;
  final bool isLoading;

  const EnhancedTransactionSummaryCard({
    super.key,
    required this.transactions,
    this.selectedTransactions = const [],
    this.isLoading = false,
  });

  @override
  State<EnhancedTransactionSummaryCard> createState() =>
      _EnhancedTransactionSummaryCardState();
}

class _EnhancedTransactionSummaryCardState
    extends State<EnhancedTransactionSummaryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _shimmerAnimation;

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

    _shimmerAnimation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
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

    return Container(
      margin: const EdgeInsets.all(8),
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
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Theme.of(
              context,
            ).colorScheme.primary.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Add haptic feedback or animation
            _animationController.forward(from: 0.95);
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(child: _buildTransactionInfo(context)),
                const SizedBox(width: 16),
                _buildAmountSection(context, totalAmount, selectedAmount),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.receipt_long_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (widget.selectedTransactions.isNotEmpty) ...[
                      TextSpan(
                        text: '${widget.selectedTransactions.length}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      TextSpan(
                        text: ' / ',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    TextSpan(
                      text: '${widget.transactions.length}',
                      style: widget.selectedTransactions.isNotEmpty
                          ? Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            )
                          : Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: 44), // Align with icon
            Text(
              '${_getTransactionText(context, widget.transactions.length)} total',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const SizedBox(width: 44), // Align with icon
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.secondaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Total Amount',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmountSection(
    BuildContext context,
    double totalAmount,
    double selectedAmount,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (widget.selectedTransactions.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppUtils.getAmountColor(
                selectedAmount,
                selectedAmount < 0,
              ).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppUtils.getAmountColor(
                  selectedAmount,
                  selectedAmount < 0,
                ).withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Selected',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppUtils.getAmountColor(
                      selectedAmount,
                      selectedAmount < 0,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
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
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '/ ${AppUtils.formatCurrencyWithProvider(context, totalAmount)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppUtils.getAmountColor(
                    totalAmount,
                    totalAmount < 0,
                  ).withValues(alpha: 0.1),
                  AppUtils.getAmountColor(
                    totalAmount,
                    totalAmount < 0,
                  ).withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppUtils.getAmountColor(
                  totalAmount,
                  totalAmount < 0,
                ).withValues(alpha: 0.2),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  totalAmount >= 0 ? 'Income' : 'Expense',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppUtils.getAmountColor(
                      totalAmount,
                      totalAmount < 0,
                    ),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppUtils.formatCurrencyWithProvider(context, totalAmount),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppUtils.getAmountColor(
                      totalAmount,
                      totalAmount < 0,
                    ),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEnhancedLoadingSkeleton(BuildContext context) {
    _animationController.repeat(reverse: true);

    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Theme.of(
                  context,
                ).colorScheme.shadow.withValues(alpha: 0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _buildShimmerContainer(44, 44, isCircle: true),
                          const SizedBox(width: 12),
                          _buildShimmerContainer(100, 18),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const SizedBox(width: 56),
                          _buildShimmerContainer(120, 14),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const SizedBox(width: 56),
                          _buildShimmerContainer(80, 12),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [_buildShimmerContainer(140, 60)],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerContainer(
    double width,
    double height, {
    bool isCircle = false,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
        borderRadius: isCircle
            ? BorderRadius.circular(height / 2)
            : BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: isCircle
            ? BorderRadius.circular(height / 2)
            : BorderRadius.circular(8),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.transparent,
                      Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.04),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.5, 1.0],
                    transform: GradientRotation(_shimmerAnimation.value),
                  ),
                ),
              ),
            ),
          ],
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
