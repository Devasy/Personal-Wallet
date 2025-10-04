import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider_pkg;
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart' as old_provider;
import '../core/providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';
import '../widgets/transaction_list_item.dart';
import '../widgets/monthly_chart.dart';
import '../widgets/net_worth_card.dart';
import '../widgets/add_expense_modal.dart';
import '../widgets/smart_animated_fab.dart';
import '../core/presentation/widgets/async_value_widget.dart';
import '../core/presentation/widgets/empty_state_widget.dart';
import 'sms_review_screen.dart';

/// HomeScreen - Riverpod Migration
///
/// Converted from old Provider to Riverpod in Step 3
///
/// Key Changes:
/// - ConsumerStatefulWidget instead of StatefulWidget
/// - ref.watch(transactionNotifierProvider) instead of Consumer
/// - AsyncValueWidget for automatic state handling
/// - ref.read().notifier for actions
/// - ref.invalidate() for refresh
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Riverpod auto-loads on mount, but we'll load accounts manually
      _loadAccounts();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadAccounts() async {
    final accountProvider = provider_pkg.Provider.of<AccountProvider>(
      context,
      listen: false,
    );
    await accountProvider.loadAccounts();
  }

  Future<void> _onRefresh() async {
    // Invalidate the transaction provider to trigger reload
    ref.invalidate(transactionNotifierProvider);
    await _loadAccounts();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the transaction provider - automatically handles loading/error/data states
    final transactionsAsync = ref.watch(transactionNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            onPressed: () {
              Navigator.pushNamed(context, '/home-riverpod');
            },
            tooltip: 'View Riverpod Demo',
          ),
          IconButton(
            icon: const Icon(Icons.sms),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SmsReviewScreen(),
                ),
              );
            },
            tooltip: 'SMS Import',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: provider_pkg.Consumer<AccountProvider>(
          builder: (context, accountProvider, child) {
            // Handle account provider loading/error states (old Provider)
            if (accountProvider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (accountProvider.error != null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(accountProvider.error!),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadAccounts,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            // Use AsyncValueWidget for transactions (Riverpod)
            return AsyncValueWidget<List<Transaction>>(
              value: transactionsAsync,
              data: (transactions) {
                // Get recent transactions (last 10)
                final recentTransactions = transactions.take(10).toList();

                return SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Net Worth Card
                      NetWorthCard(netWorth: accountProvider.netWorth),

                      const SizedBox(height: 24),

                      // Monthly Chart
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'This Month',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 200,
                                child:
                                    provider_pkg.Consumer<
                                      old_provider.TransactionProvider
                                    >(
                                      builder: (context, transactionProvider, _) {
                                        // MonthlyChart still uses old TransactionProvider
                                        // Will be updated in Step 4
                                        return MonthlyChart(
                                          transactionProvider:
                                              transactionProvider,
                                        );
                                      },
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Recent Transactions
                      Text(
                        'Recent Transactions',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),

                      if (recentTransactions.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Column(
                                children: [
                                  const Icon(
                                    Icons.receipt_long,
                                    size: 64,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'No transactions yet',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Add your first transaction to get started',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(color: Colors.grey),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      else
                        ...recentTransactions.map((transaction) {
                          final account = accountProvider.getAccountById(
                            transaction.accountId,
                          );
                          return TransactionListItem(
                            transaction: transaction,
                            account: account,
                            onTap: () => _showTransactionDetails(
                              transaction,
                              accountProvider,
                            ),
                            onEdit: null, // Not editable from home screen
                            onDelete: null, // Not deletable from home screen
                          );
                        }),

                      const SizedBox(height: 80), // Extra space for FAB
                    ],
                  ),
                );
              },
              isEmpty: (transactions) => transactions.isEmpty,
              empty: EmptyStateWidget(
                icon: Icons.receipt_long,
                title: 'No Transactions',
                subtitle: 'Add your first transaction to get started',
                action: ElevatedButton.icon(
                  onPressed: _showAddTransactionDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Transaction'),
                ),
              ),
            );
          },
        ),
      ),
      floatingActionButton: SmartAnimatedFAB(
        scrollController: _scrollController,
        onPressed: () => _showAddTransactionDialog(),
        icon: const Icon(Icons.add),
        label: 'Add Expense',
        heroTag: "home_fab",
      ),
    );
  }

  void _showTransactionDetails(
    Transaction transaction,
    AccountProvider accountProvider,
  ) {
    final account = accountProvider.getAccountById(transaction.accountId);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(transaction.description),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Amount: ${AppUtils.formatAccountCurrency(transaction.amount, account?.currencyCode ?? transaction.originalCurrency)}',
            ),
            Text('Category: ${transaction.category}'),
            Text('Date: ${AppUtils.formatDateTime(transaction.timestamp)}'),
            if (transaction.forWhom != null)
              Text('For: ${transaction.forWhom}'),
            if (transaction.notes != null) Text('Notes: ${transaction.notes}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAddTransactionDialog() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseModal(),
    );

    // Refresh using Riverpod invalidation
    ref.invalidate(transactionNotifierProvider);
    await _loadAccounts();
  }
}
