import 'package:flutter/material.dart';

class EnhancedEmptyTransactionState extends StatefulWidget {
  final String? title;
  final String? message;
  final IconData? icon;
  final VoidCallback? onActionPressed;
  final String? actionText;
  final bool isSearchResult;

  const EnhancedEmptyTransactionState({
    super.key,
    this.title,
    this.message,
    this.icon,
    this.onActionPressed,
    this.actionText,
    this.isSearchResult = false,
  });

  const EnhancedEmptyTransactionState.noTransactions({
    super.key,
    this.onActionPressed,
    this.actionText,
  }) : title = 'No Transactions Yet',
       message =
           'Start tracking your finances by adding your first transaction',
       icon = Icons.receipt_long_outlined,
       isSearchResult = false;

  const EnhancedEmptyTransactionState.noSearchResults({super.key})
    : title = 'No Results Found',
      message =
          'Try adjusting your search criteria or filters to find transactions',
      icon = Icons.search_off_outlined,
      isSearchResult = true,
      onActionPressed = null,
      actionText = null;

  const EnhancedEmptyTransactionState.noAccountTransactions({
    super.key,
    required String accountName,
    this.onActionPressed,
    this.actionText,
  }) : title = 'No Transactions',
       message =
           'No transactions found for $accountName. Start by adding some transactions.',
       icon = Icons.account_balance_wallet_outlined,
       isSearchResult = false;

  @override
  State<EnhancedEmptyTransactionState> createState() =>
      _EnhancedEmptyTransactionStateState();
}

class _EnhancedEmptyTransactionStateState
    extends State<EnhancedEmptyTransactionState>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _mainController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _mainController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_mainController, _pulseController]),
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Transform.translate(
              offset: Offset(0, _slideAnimation.value),
              child: _buildEnhancedEmptyState(context),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEnhancedEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAnimatedIcon(context),
            const SizedBox(height: 32),
            _buildTitle(context),
            const SizedBox(height: 12),
            _buildMessage(context),
            if (widget.onActionPressed != null &&
                widget.actionText != null) ...[
              const SizedBox(height: 32),
              _buildActionButton(context),
            ],
            if (widget.isSearchResult) ...[
              const SizedBox(height: 24),
              _buildSearchSuggestions(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedIcon(BuildContext context) {
    return Transform.scale(
      scale: _pulseAnimation.value,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: 0.2),
              Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: 0.05),
            ],
          ),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.1),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.primaryContainer.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.icon ?? Icons.receipt_long_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      widget.title ?? 'No Data',
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.bold,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage(BuildContext context) {
    return Text(
      widget.message ?? 'No data available',
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        height: 1.5,
      ),
      textAlign: TextAlign.center,
      maxLines: 3,
    );
  }

  Widget _buildActionButton(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: widget.onActionPressed,
        icon: const Icon(Icons.add_rounded),
        label: Text(widget.actionText!),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchSuggestions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'Search Tips',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...const [
            '• Try broader search terms',
            '• Check your date range filters',
            '• Clear category or account filters',
            '• Search by amount or description',
          ].map(
            (tip) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                tip,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
