import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import '../utils/app_utils.dart';
import '../services/transaction_actions_service.dart';
import '../core/animations/app_animations.dart';

class TransactionListItem extends StatefulWidget {
  final Transaction transaction;
  final Account? account;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onDuplicate;
  final VoidCallback? onLongPress;
  final bool isSelected;
  final String? heroTag;
  final bool showDate;
  final bool showTime;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.account,
    this.onTap,
    this.onEdit,
    this.onDelete,
    this.onDuplicate,
    this.onLongPress,
    this.isSelected = false,
    this.heroTag,
    this.showDate = true,
    this.showTime = true,
  });

  @override
  State<TransactionListItem> createState() => _TransactionListItemState();
}

class _TransactionListItemState extends State<TransactionListItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: AppCurves.softEntry),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: AppCurves.standard),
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
    final categoryIcon = AppUtils.getCategoryIcon(
      widget.transaction.category.toLowerCase().replaceAll(' ', '_'),
    );

    final amountColor = AppUtils.getAmountColor(
      widget.transaction.convertedAmount,
      widget.transaction.isDebit,
    );

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: widget.isSelected
                    ? Theme.of(
                        context,
                      ).colorScheme.primaryContainer.withValues(alpha: 0.3)
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: widget.onTap,
                  onLongPress:
                      widget.onLongPress ??
                      () => _showTransactionActions(context),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    child: Row(
                      children: [
                        // Hero animated icon
                        Hero(
                          tag:
                              widget.heroTag ??
                              AppAnimations.transactionHeroTag(
                                widget.transaction.id,
                              ),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: _getCategoryColor(context),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: _getCategoryColor(
                                    context,
                                  ).withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              categoryIcon,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Transaction details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Transaction title and amount row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      widget.transaction.description,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    AppUtils.formatAccountCurrency(
                                      widget.transaction.amount,
                                      widget.account?.currencyCode ??
                                          widget.transaction.originalCurrency,
                                    ),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: amountColor,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 4),

                              // Subtitle row with category, account, and time
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        // Category chip
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _getCategoryColor(
                                              context,
                                            ).withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            widget.transaction.category,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: _getCategoryColor(
                                                    context,
                                                  ),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                        ),

                                        if (widget.account != null) ...[
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.account_balance_wallet,
                                            size: 12,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 2),
                                          Flexible(
                                            child: Text(
                                              widget.account!.name,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],

                                        if (widget.transaction.forWhom !=
                                            null) ...[
                                          const SizedBox(width: 8),
                                          Icon(
                                            Icons.person,
                                            size: 12,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 2),
                                          Flexible(
                                            child: Text(
                                              widget.transaction.forWhom!,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),

                                  // Date and time
                                  if (widget.showDate || widget.showTime)
                                    Text(
                                      _formatDateTime(),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showTransactionActions(BuildContext context) {
    TransactionActionsService.showTransactionActionsModal(
      context: context,
      transaction: widget.transaction,
      onEdit: widget.onEdit,
      onDelete: widget.onDelete,
      onDuplicate: widget.onDuplicate,
    );
  }

  Color _getCategoryColor(BuildContext context) {
    // Generate a color based on the category name for consistency
    final categoryColors = [
      Theme.of(context).colorScheme.primary,
      Theme.of(context).colorScheme.secondary,
      Theme.of(context).colorScheme.tertiary,
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.indigo,
      Colors.pink,
    ];

    final hash = widget.transaction.category.hashCode;
    return categoryColors[hash.abs() % categoryColors.length];
  }

  String _formatDateTime() {
    final now = DateTime.now();
    final transactionDate = widget.transaction.timestamp;
    final today = DateTime(now.year, now.month, now.day);
    final transactionDay = DateTime(
      transactionDate.year,
      transactionDate.month,
      transactionDate.day,
    );

    if (widget.showDate && widget.showTime) {
      if (transactionDay == today) {
        return DateFormat.Hm().format(transactionDate);
      } else if (transactionDay == today.subtract(const Duration(days: 1))) {
        return 'Yesterday ${DateFormat.Hm().format(transactionDate)}';
      } else if (transactionDate.year == now.year) {
        return DateFormat('MMM dd, HH:mm').format(transactionDate);
      } else {
        return DateFormat('MMM dd yyyy, HH:mm').format(transactionDate);
      }
    } else if (widget.showDate) {
      if (transactionDay == today) {
        return 'Today';
      } else if (transactionDay == today.subtract(const Duration(days: 1))) {
        return 'Yesterday';
      } else if (transactionDate.year == now.year) {
        return DateFormat('MMM dd').format(transactionDate);
      } else {
        return DateFormat('MMM dd yyyy').format(transactionDate);
      }
    } else if (widget.showTime) {
      return DateFormat.Hm().format(transactionDate);
    }

    return '';
  }
}
