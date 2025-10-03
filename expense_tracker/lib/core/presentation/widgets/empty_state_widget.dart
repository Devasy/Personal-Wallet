import 'package:flutter/material.dart';

/// A reusable empty state widget that displays when there's no data to show.
/// 
/// This widget provides a consistent empty state UI throughout the app, showing:
/// - An icon representing the empty state
/// - A title message
/// - An optional subtitle with more details
/// - An optional action button (e.g., "Add First Item")
/// 
/// Example:
/// ```dart
/// EmptyStateWidget(
///   icon: Icons.receipt_long,
///   title: 'No transactions yet',
///   subtitle: 'Add your first transaction to get started',
/// )
/// 
/// EmptyStateWidget(
///   icon: Icons.account_balance_wallet,
///   title: 'No accounts',
///   subtitle: 'Create an account to start tracking expenses',
///   action: ElevatedButton(
///     onPressed: () => createAccount(),
///     child: Text('Create Account'),
///   ),
/// )
/// ```
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 80,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
