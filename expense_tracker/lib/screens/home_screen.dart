import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';
import '../widgets/transaction_list_item.dart';
import '../widgets/monthly_chart.dart';
import '../widgets/net_worth_card.dart';
import '../widgets/add_expense_modal.dart';
import 'sms_review_screen.dart';
import 'sms_settings_screen.dart';
import 'currency_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );
    final transactionProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );

    await Future.wait([
      accountProvider.loadAccounts(),
      transactionProvider.loadTransactions(),
    ]);
  }

  Future<void> _onRefresh() async {
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Tracker'),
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
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'sms_settings':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SmsSettingsScreen(),
                    ),
                  );
                  break;
                case 'select_currency':
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CurrencySelectionScreen(),
                    ),
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'sms_settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('SMS Settings'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'select_currency',
                child: Row(
                  children: [
                    Icon(Icons.monetization_on),
                    SizedBox(width: 8),
                    Text('Select Currency'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: Consumer2<AccountProvider, TransactionProvider>(
          builder: (context, accountProvider, transactionProvider, child) {
            if (accountProvider.isLoading || transactionProvider.isLoading) {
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
                      onPressed: _loadData,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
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
                            child: MonthlyChart(
                              transactionProvider: transactionProvider,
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

                  if (transactionProvider.recentTransactions.isEmpty)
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
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: Colors.grey),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Add your first transaction to get started',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: Colors.grey),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    ...transactionProvider.recentTransactions.map((
                      transaction,
                    ) {
                      final account = accountProvider.getAccountById(
                        transaction.accountId,
                      );
                      return TransactionListItem(
                        transaction: transaction,
                        account: account,
                        onTap: () => _showTransactionDetails(transaction),
                        onEdit: null, // Not editable from home screen
                        onDelete: null, // Not deletable from home screen
                      );
                    }),

                  const SizedBox(height: 80), // Extra space for FAB
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "home_fab",
        onPressed: () => _showAddTransactionDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }

  void _showTransactionDetails(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(transaction.description),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Amount: ${AppUtils.formatCurrencyWithProvider(context, transaction.convertedAmount)}',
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

    // Refresh the data after adding transaction
    await _loadData();
  }
}
