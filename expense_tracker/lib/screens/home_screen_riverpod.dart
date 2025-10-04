import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/transaction_provider.dart';
import '../core/presentation/widgets/async_value_widget.dart';
import '../core/presentation/widgets/empty_state_widget.dart';
import '../models/transaction.dart';
import '../widgets/transaction_list_item.dart';
import '../widgets/monthly_chart.dart';
import '../widgets/net_worth_card.dart';
import '../widgets/add_expense_modal.dart';
import 'sms_review_screen.dart';

// Still using old Provider for account until we migrate it
import 'package:provider/provider.dart' as provider_pkg;
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart' as old_provider;

/// HomeScreen using Riverpod (modern version)
///
/// This demonstrates the new pattern with:
/// - ConsumerWidget instead of StatefulWidget
/// - AsyncValueWidget for automatic state handling
/// - ref.watch for reactive data
/// - Much cleaner and less boilerplate code
class HomeScreenRiverpod extends ConsumerStatefulWidget {
  const HomeScreenRiverpod({super.key});

  @override
  ConsumerState<HomeScreenRiverpod> createState() => _HomeScreenRiverpodState();
}

class _HomeScreenRiverpodState extends ConsumerState<HomeScreenRiverpod> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    // Refresh both providers
    ref.invalidate(transactionNotifierProvider);
    // TODO: Will add account refresh when we migrate account provider
  }

  @override
  Widget build(BuildContext context) {
    // Watch the transaction provider using Riverpod
    final transactionsAsync = ref.watch(transactionNotifierProvider);
    final recentTransactionsAsync = ref.watch(recentTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker (Riverpod)'),
        actions: [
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
        child: AsyncValueWidget<List<Transaction>>(
          value: transactionsAsync,
          data: (transactions) {
            return SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Net Worth Card (still using old provider for now)
                  provider_pkg.Consumer<AccountProvider>(
                    builder: (context, accountProvider, child) {
                      return NetWorthCard(netWorth: accountProvider.netWorth);
                    },
                  ),

                  const SizedBox(height: 24),

                  // Monthly Chart (still using old provider for now)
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
                                  builder:
                                      (context, transactionProvider, child) {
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Transactions',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate to full transaction list
                        },
                        child: const Text('See All'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Transaction List with AsyncValueWidget for recent transactions
                  AsyncValueWidget<List<Transaction>>(
                    value: recentTransactionsAsync,
                    data: (recentTransactions) {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: recentTransactions.length,
                        itemBuilder: (context, index) {
                          return TransactionListItem(
                            transaction: recentTransactions[index],
                            onTap: () {
                              // TODO: Navigate to transaction detail
                            },
                            onDelete: () async {
                              // Delete using new Riverpod provider
                              await ref
                                  .read(transactionNotifierProvider.notifier)
                                  .deleteTransaction(
                                    recentTransactions[index].id,
                                  );
                            },
                          );
                        },
                      );
                    },
                    isEmpty: (transactions) => transactions.isEmpty,
                    empty: EmptyStateWidget(
                      icon: Icons.receipt_long,
                      title: 'No transactions yet',
                      subtitle: 'Add your first transaction to get started',
                      action: ElevatedButton.icon(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            builder: (context) => const AddExpenseModal(),
                          );
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add Transaction'),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          isEmpty: (transactions) => transactions.isEmpty,
          empty: Center(
            child: EmptyStateWidget(
              icon: Icons.receipt_long,
              title: 'No transactions yet',
              subtitle:
                  'Start tracking your expenses by adding your first transaction',
              action: ElevatedButton.icon(
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (context) => const AddExpenseModal(),
                  );
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Transaction'),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            builder: (context) => const AddExpenseModal(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
