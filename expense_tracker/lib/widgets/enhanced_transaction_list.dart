import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import '../widgets/enhanced_transaction_list_item.dart';
import '../widgets/enhanced_date_separator.dart';
import '../widgets/enhanced_empty_transaction_state.dart';

class EnhancedTransactionList extends StatelessWidget {
  final List<Transaction> transactions;
  final List<Account> accounts;
  final List<Transaction> selectedTransactions;
  final Function(Transaction)? onTransactionTap;
  final Function(Transaction)? onTransactionLongPress;
  final Function(Transaction)? onEdit;
  final Function(Transaction)? onDelete;
  final ScrollController? scrollController;
  final Widget? emptyWidget;
  final bool showDateSeparators;

  const EnhancedTransactionList({
    super.key,
    required this.transactions,
    required this.accounts,
    this.selectedTransactions = const [],
    this.onTransactionTap,
    this.onTransactionLongPress,
    this.onEdit,
    this.onDelete,
    this.scrollController,
    this.emptyWidget,
    this.showDateSeparators = true,
  });

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return emptyWidget ?? _buildDefaultEmptyState(context);
    }

    if (!showDateSeparators) {
      return _buildSimpleList();
    }

    return _buildGroupedList();
  }

  Widget _buildSimpleList() {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      itemCount: transactions.length,
      // Add cache extent for better performance
      cacheExtent: 100,
      // Add repaint boundary for performance
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        final transaction = transactions[index];
        final account = accounts.firstWhere(
          (acc) => acc.id == transaction.accountId,
          orElse: () => Account(
            id: '',
            name: 'Unknown Account',
            type: AccountType.checking,
            balance: 0,
            currencyCode: 'USD',
            color: 0xFF2196F3,
            createdAt: DateTime.now(),
          ),
        );

        final isSelected = selectedTransactions.any(
          (t) => t.id == transaction.id,
        );

        return Container(
          decoration: isSelected
              ? BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                )
              : null,
          child: TransactionListItem(
            transaction: transaction,
            account: account,
            isSelected: isSelected,
            heroTag: 'simple-list-${transaction.id}',
            onTap: () => onTransactionTap?.call(transaction),
            onEdit: onEdit != null ? () => onEdit?.call(transaction) : null,
            onDelete: onDelete != null
                ? () => onDelete?.call(transaction)
                : null,
          ),
        );
      },
    );
  }

  Widget _buildGroupedList() {
    final groupedTransactions = _groupTransactionsByDate(transactions);

    return ListView.builder(
      controller: scrollController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      itemCount: _calculateItemCount(groupedTransactions),
      // Add cache extent for better performance
      cacheExtent: 100,
      // Add repaint boundaries for performance
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        return _buildGroupedItem(context, groupedTransactions, index);
      },
    );
  }

  int _calculateItemCount(
    Map<DateTime, List<Transaction>> groupedTransactions,
  ) {
    int count = 0;
    for (final dayTransactions in groupedTransactions.values) {
      count +=
          1 + dayTransactions.length; // 1 for date separator + transactions
    }
    return count;
  }

  Widget _buildGroupedItem(
    BuildContext context,
    Map<DateTime, List<Transaction>> groupedTransactions,
    int index,
  ) {
    int currentIndex = 0;

    for (final entry in groupedTransactions.entries) {
      final date = entry.key;
      final dayTransactions = entry.value;

      // Check if this is the date separator
      if (currentIndex == index) {
        final dayTotal = dayTransactions.fold<double>(
          0,
          (sum, transaction) =>
              sum +
              (transaction.isDebit
                  ? -transaction.convertedAmount
                  : transaction.convertedAmount),
        );
        return EnhancedDateSeparator(
          date: date,
          totalAmount: dayTotal,
          transactionCount: dayTransactions.length,
        );
      }
      currentIndex++;

      // Check if this is one of the transactions for this date
      for (int i = 0; i < dayTransactions.length; i++) {
        if (currentIndex == index) {
          final transaction = dayTransactions[i];
          final account = accounts.firstWhere(
            (acc) => acc.id == transaction.accountId,
            orElse: () => Account(
              id: '',
              name: 'Unknown Account',
              type: AccountType.checking,
              balance: 0,
              currencyCode: 'USD',
              color: 0xFF2196F3,
              createdAt: DateTime.now(),
            ),
          );

          final isSelected = selectedTransactions.any(
            (t) => t.id == transaction.id,
          );

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              decoration: isSelected
                  ? BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.primaryContainer.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    )
                  : null,
              child: TransactionListItem(
                transaction: transaction,
                account: account,
                isSelected: isSelected,
                heroTag: 'grouped-list-${transaction.id}',
                showDate: false, // Date is already shown in separator
                onTap: () => onTransactionTap?.call(transaction),
                onEdit: onEdit != null ? () => onEdit?.call(transaction) : null,
                onDelete: onDelete != null
                    ? () => onDelete?.call(transaction)
                    : null,
              ),
            ),
          );
        }
        currentIndex++;
      }
    }

    return const SizedBox.shrink();
  }

  Map<DateTime, List<Transaction>> _groupTransactionsByDate(
    List<Transaction> transactions,
  ) {
    final Map<DateTime, List<Transaction>> grouped = {};

    for (final transaction in transactions) {
      final date = DateTime(
        transaction.timestamp.year,
        transaction.timestamp.month,
        transaction.timestamp.day,
      );

      if (grouped[date] == null) {
        grouped[date] = [];
      }
      grouped[date]!.add(transaction);
    }

    // Sort by date (most recent first)
    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    // Sort transactions within each day by time (most recent first)
    for (final entry in sortedEntries) {
      entry.value.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }

    return Map.fromEntries(sortedEntries);
  }

  Widget _buildDefaultEmptyState(BuildContext context) {
    return const EnhancedEmptyTransactionState.noTransactions();
  }
}
