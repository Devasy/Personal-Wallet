import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider_pkg;
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart' as old_provider;
import '../core/providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';
import '../widgets/add_expense_modal.dart';
import '../widgets/transaction_summary_card.dart';
import '../widgets/enhanced_transaction_list.dart';
import '../widgets/empty_transaction_state.dart';
import '../core/presentation/widgets/async_value_widget.dart';

/// ExpenseScreen - Riverpod Migration
/// 
/// Converted from old Provider to Riverpod in Step 3
/// 
/// Key Changes:
/// - ConsumerStatefulWidget instead of StatefulWidget
/// - ref.watch(transactionNotifierProvider) for all transactions
/// - ref.watch(transactionsByAccountProvider(accountId)) for filtered transactions
/// - AsyncValueWidget for automatic state handling
/// - ref.invalidate() for refresh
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
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  Future<void> _onRefresh() async {
    // Invalidate the appropriate provider to trigger reload
    if (widget.accountId != null) {
      ref.invalidate(transactionsByAccountProvider(widget.accountId!));
    } else {
      ref.invalidate(transactionNotifierProvider);
    }
  }

  List<Transaction> _filterBySearch(List<Transaction> transactions) {
    if (_searchQuery.isEmpty) {
      return transactions;
    }

    return transactions.where((transaction) {
      return transaction.description.toLowerCase().contains(_searchQuery) ||
          transaction.category.toLowerCase().contains(_searchQuery) ||
          (transaction.forWhom != null &&
              transaction.forWhom!.toLowerCase().contains(_searchQuery)) ||
          AppUtils.formatCurrency(transaction.convertedAmount)
              .contains(_searchQuery);
    }).toList();
  }

  Future<void> _loadSampleData() async {
    // Use old provider for now since insertSampleData is not migrated yet
    final oldProvider = provider_pkg.Provider.of<old_provider.TransactionProvider>(
      context,
      listen: false,
    );

    await oldProvider.insertSampleData();
    
    // Refresh Riverpod data
    ref.invalidate(transactionNotifierProvider);
  }

  @override
  Widget build(BuildContext context) {
    // Watch the appropriate provider based on whether we're filtering by account
    final transactionsAsync = widget.accountId != null
        ? ref.watch(transactionsByAccountProvider(widget.accountId!))
        : ref.watch(transactionNotifierProvider);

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
            ],
          ),
        ],
      ),
      body: provider_pkg.Consumer<AccountProvider>(
        builder: (context, accountProvider, child) {
          // Use AsyncValueWidget for transaction data
          return AsyncValueWidget<List<Transaction>>(
            value: transactionsAsync,
            data: (transactions) {
              // Apply search filter
              final filteredTransactions = _filterBySearch(transactions);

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
                            onRefresh: _onRefresh,
                            child: EnhancedTransactionList(
                              transactions: filteredTransactions,
                              accounts: accountProvider.accounts,
                              onTransactionTap: _showTransactionDetails,
                              onEdit: _editTransaction,
                              onDelete: _deleteTransaction,
                            ),
                          ),
                  ),
                ],
              );
            },
            isEmpty: (transactions) => transactions.isEmpty && _searchQuery.isEmpty,
            empty: widget.accountName != null
                ? EmptyTransactionState.noAccountTransactions(
                    accountName: widget.accountName!,
                    onActionPressed: _navigateToAddTransaction,
                  )
                : EmptyTransactionState.noTransactions(
                    onActionPressed: _navigateToAddTransaction,
                  ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "expense_new_fab",
        onPressed: _navigateToAddTransaction,
        child: const Icon(Icons.add),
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
      // Refresh using Riverpod
      ref.invalidate(transactionNotifierProvider);
    });
  }

  void _showImportDialog() {
    showDialog(
      context: context,
      builder: (context) => const AlertDialog(
        title: Text('Import Transactions'),
        content: Text('Import functionality coming soon!'),
      ),
    );
  }

  void _showExportDialog() {
    // TODO: Implement export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Export functionality coming soon!')),
    );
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
      builder: (context) => const AddExpenseModal(),
    ).then((_) {
      // Refresh using Riverpod
      ref.invalidate(transactionNotifierProvider);
    });
  }

  void _deleteTransaction(Transaction transaction) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text(
          'Are you sure you want to delete "${transaction.description}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      try {
        // Use Riverpod notifier for deletion
        await ref.read(transactionNotifierProvider.notifier)
            .deleteTransaction(transaction.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Transaction deleted successfully'),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete transaction: $e')),
          );
        }
      }
    }
  }
}
