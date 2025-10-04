import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/transaction_provider.dart';
import '../core/providers/account_provider.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';
import '../widgets/add_expense_modal.dart';
import '../widgets/transaction_summary_card.dart';
import '../widgets/enhanced_transaction_list.dart';
import '../widgets/empty_transaction_state.dart';
import '../widgets/csv_import_widget.dart';
import '../widgets/csv_export_widget.dart';
import '../widgets/delete_transaction_dialog.dart';
import '../widgets/smart_animated_fab.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  final String? accountId;
  final String? accountName;

  const ExpenseScreen({super.key, this.accountId, this.accountName});

  @override
  ConsumerState<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  List<Transaction> _getFilteredTransactions(
    List<Transaction> allTransactions,
  ) {
    // First filter by account if specified
    final accountFilteredTransactions = widget.accountId != null
        ? allTransactions
              .where((transaction) => transaction.accountId == widget.accountId)
              .toList()
        : allTransactions;

    if (_searchQuery.isEmpty) {
      return accountFilteredTransactions;
    } else {
      return accountFilteredTransactions.where((transaction) {
        return transaction.description.toLowerCase().contains(_searchQuery) ||
            transaction.category.toLowerCase().contains(_searchQuery) ||
            (transaction.forWhom != null &&
                transaction.forWhom!.toLowerCase().contains(_searchQuery)) ||
            AppUtils.formatCurrency(
              transaction.convertedAmount,
            ).contains(_searchQuery);
      }).toList();
    }
  }

  Future<void> _loadSampleData() async {
    // TODO: Implement insertSampleData in TransactionNotifier if needed
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Sample data feature not yet implemented')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? _buildSearchField()
            : Text(
                widget.accountName != null
                    ? '${widget.accountName} Transactions'
                    : 'Transactions',
              ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                  _searchFocusNode.unfocus();
                } else {
                  _isSearching = true;
                  _searchFocusNode.requestFocus();
                }
              });
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'import':
                  _showImportDialog();
                  break;
                case 'export':
                  _showExportDialog();
                  break;
                case 'sample_data':
                  _loadSampleData();
                  break;
                case 'settings':
                  Navigator.pushNamed(context, '/settings');
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'import',
                child: Row(
                  children: [
                    Icon(Icons.file_upload),
                    SizedBox(width: 8),
                    Text('Import CSV'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.file_download),
                    SizedBox(width: 8),
                    Text('Export CSV'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'sample_data',
                child: Row(
                  children: [
                    Icon(Icons.data_usage),
                    SizedBox(width: 8),
                    Text('Load Sample Data'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings),
                    SizedBox(width: 8),
                    Text('Settings'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer(
        builder: (context, ref, child) {
          final transactionsAsync = ref.watch(transactionNotifierProvider);

          return transactionsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(error.toString()),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        ref.invalidate(transactionNotifierProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (transactions) {
              final filteredTransactions = _getFilteredTransactions(
                transactions,
              );

              return Column(
                children: [
                  // Transaction Summary Card
                  TransactionSummaryCard(
                    transactions: filteredTransactions,
                    isLoading: false,
                  ),

                  // Enhanced Transaction List
                  Expanded(
                    child: filteredTransactions.isEmpty
                        ? (_searchQuery.isNotEmpty
                              ? const EmptyTransactionState.noSearchResults()
                              : widget.accountName != null
                              ? EmptyTransactionState.noAccountTransactions(
                                  accountName: widget.accountName!,
                                  onActionPressed: _navigateToAddTransaction,
                                )
                              : EmptyTransactionState.noTransactions(
                                  onActionPressed: _navigateToAddTransaction,
                                ))
                        : RefreshIndicator(
                            onRefresh: () async {
                              ref.invalidate(transactionNotifierProvider);
                            },
                            child: Consumer(
                              builder: (context, ref, child) {
                                final accountsAsync = ref.watch(
                                  accountNotifierProvider,
                                );
                                return accountsAsync.when(
                                  loading: () => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                  error: (error, stack) => Center(
                                    child: Text('Error loading accounts'),
                                  ),
                                  data: (accounts) => EnhancedTransactionList(
                                    scrollController: _scrollController,
                                    transactions: filteredTransactions,
                                    accounts: accounts,
                                    onTransactionTap: _showTransactionDetails,
                                    onEdit: _editTransaction,
                                    onDelete: _deleteTransaction,
                                  ),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: SmartAnimatedFAB(
        scrollController: _scrollController,
        onPressed: _navigateToAddTransaction,
        icon: const Icon(Icons.add),
        label: 'Add Expense',
        heroTag: "expense_fab",
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      decoration: const InputDecoration(
        hintText: 'Search transactions...',
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.white70),
      ),
      style: const TextStyle(color: Colors.white),
      onChanged: (value) {
        setState(() {
          _searchQuery = value.toLowerCase();
        });
      },
    );
  }

  void _navigateToAddTransaction() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const AddExpenseModal(),
    ).then((_) {
      ref.invalidate(transactionNotifierProvider);
    });
  }

  void _showImportDialog() {
    showDialog(
      context: context,
      builder: (context) => const CSVImportWidget(),
    ).then((_) {
      ref.invalidate(transactionNotifierProvider);
    });
  }

  void _showExportDialog() {
    showDialog(context: context, builder: (context) => const CSVExportWidget());
  }

  void _showTransactionDetails(Transaction transaction) {
    // TODO: Implement transaction details page
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Transaction details: ${transaction.description}'),
      ),
    );
  }

  void _editTransaction(Transaction transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddExpenseModal(transactionToEdit: transaction),
    ).then((result) {
      if (result == true) {
        ref.invalidate(transactionNotifierProvider);
      }
    });
  }

  void _deleteTransaction(Transaction transaction) {
    DeleteTransactionDialog.show(
      context: context,
      transaction: transaction,
      onConfirm: () async {
        try {
          final transactionNotifier = ref.read(
            transactionNotifierProvider.notifier,
          );
          await transactionNotifier.deleteTransaction(transaction.id);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Transaction deleted successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to delete transaction: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
    );
  }
}
