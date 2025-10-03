import 'package:flutter/material.dart';
import '../models/transaction.dart';

class TransactionAction {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;
  final bool isDestructive;

  const TransactionAction({
    required this.label,
    required this.icon,
    this.onTap,
    this.color,
    this.isDestructive = false,
  });
}

class TransactionActionsService {
  static List<TransactionAction> getTransactionActions({
    required BuildContext context,
    required Transaction transaction,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
    VoidCallback? onDuplicate,
  }) {
    return [
      TransactionAction(label: 'Edit', icon: Icons.edit, onTap: onEdit),
      TransactionAction(
        label: 'Duplicate',
        icon: Icons.copy,
        onTap: onDuplicate,
      ),
      TransactionAction(
        label: 'Delete',
        icon: Icons.delete,
        color: Theme.of(context).colorScheme.error,
        isDestructive: true,
        onTap: onDelete,
      ),
    ];
  }

  static void showTransactionActionsModal({
    required BuildContext context,
    required Transaction transaction,
    VoidCallback? onEdit,
    VoidCallback? onDelete,
    VoidCallback? onDuplicate,
  }) {
    final actions = getTransactionActions(
      context: context,
      transaction: transaction,
      onEdit: onEdit,
      onDelete: onDelete,
      onDuplicate: onDuplicate,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => TransactionActionsBottomSheet(
        transaction: transaction,
        actions: actions,
      ),
    );
  }
}

class TransactionActionsBottomSheet extends StatelessWidget {
  final Transaction transaction;
  final List<TransactionAction> actions;

  const TransactionActionsBottomSheet({
    super.key,
    required this.transaction,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // Transaction info header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    transaction.isDebit
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: transaction.isDebit ? Colors.red : Colors.green,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.description,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        transaction.category,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Action items
          ...actions.map(
            (action) => ListTile(
              leading: Icon(
                action.icon,
                color: action.color ?? Theme.of(context).colorScheme.onSurface,
              ),
              title: Text(
                action.label,
                style: TextStyle(
                  color:
                      action.color ?? Theme.of(context).colorScheme.onSurface,
                  fontWeight: action.isDestructive ? FontWeight.w600 : null,
                ),
              ),
              onTap: action.onTap == null
                  ? null
                  : () {
                      Navigator.pop(context);
                      action.onTap!();
                    },
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
