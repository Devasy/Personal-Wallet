import 'package:flutter/material.dart';
import '../utils/app_utils.dart';

class NetWorthCard extends StatelessWidget {
  final double netWorth;

  const NetWorthCard({super.key, required this.netWorth});

  @override
  Widget build(BuildContext context) {
    final netWorthColor = AppUtils.getNetWorthColor(netWorth);
    final formattedNetWorth = AppUtils.formatCurrencyWithProvider(context, netWorth.abs());

    return Card(
      elevation: 4,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primaryContainer,
              Theme.of(
                context,
              ).colorScheme.primaryContainer.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hey there! 👋',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
                children: [
                  const TextSpan(text: "You're currently worth "),
                  TextSpan(
                    text: netWorth >= 0
                        ? formattedNetWorth
                        : '-$formattedNetWorth',
                    style: TextStyle(color: netWorthColor, fontSize: 32),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  netWorth >= 0 ? Icons.trending_up : Icons.trending_down,
                  color: netWorthColor,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  netWorth >= 0
                      ? 'Great job managing your finances!'
                      : 'Time to review your spending',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(
                      context,
                    ).colorScheme.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
