import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import '../utils/app_utils.dart';

class TransactionListItem extends StatelessWidget {
  final Transaction transaction;
  final Account? account;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.account,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final categoryIcon = AppUtils.getCategoryIcon(
      transaction.category.toLowerCase().replaceAll(' ', '_'),
    );

    final amountColor = AppUtils.getAmountColor(
      transaction.convertedAmount,
      transaction.isDebit,
    );

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            categoryIcon,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          transaction.description,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${transaction.category} • ${account?.name ?? 'Unknown Account'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              AppUtils.formatDateTime(transaction.timestamp),
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Colors.grey),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${transaction.isDebit ? '-' : '+'}${AppUtils.formatAccountCurrency(transaction.amount, account?.currencyCode ?? transaction.originalCurrency)}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: amountColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (transaction.forWhom != null)
              Text(
                'for ${transaction.forWhom}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
