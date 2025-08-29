import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';
import '../widgets/add_expense_modal.dart';
import '../widgets/transaction_summary_card.dart';
import '../widgets/enhanced_transaction_list.dart';
import '../widgets/empty_transaction_state.dart';
import '../widgets/csv_import_widget.dart';
import '../widgets/csv_export_widget.dart';

class ExpenseScreen extends StatefulWidget {
  final String? accountId;
  final String? accountName;

  const ExpenseScreen({super.key, this.accountId, this.accountName});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<Transaction> _filteredTransactions = [];
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTransactions();
    });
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
      _filterTransactions();
    });
  }

  void _loadTransactions() {
    final transactionProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );
    transactionProvider.loadTransactions();
    _filterTransactions();
  }

  void _filterTransactions() {
    final transactionProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );
    final allTransactions = transactionProvider.transactions;

    // First filter by account if specified
    final accountFilteredTransactions = widget.accountId != null
        ? allTransactions
              .where((transaction) => transaction.accountId == widget.accountId)
              .toList()
        : allTransactions;

    if (_searchQuery.isEmpty) {
      _filteredTransactions = accountFilteredTransactions;
    } else {
      _filteredTransactions = accountFilteredTransactions.where((transaction) {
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
    final transactionProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );

    await transactionProvider.insertSampleData();
    setState(() {
      _filterTransactions();
    });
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
      body: Consumer2<TransactionProvider, AccountProvider>(
        builder: (context, transactionProvider, accountProvider, child) {
          if (transactionProvider.isLoading) {
            return const TransactionLoadingSkeleton();
          }

          if (transactionProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(transactionProvider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadTransactions,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Update filtered transactions when provider data changes
          _filterTransactions();

          return Column(
            children: [
              // Transaction Summary Card
              TransactionSummaryCard(
                transactions: _filteredTransactions,
                isLoading: transactionProvider.isLoading,
              ),

              // Enhanced Transaction List
              Expanded(
                child: _filteredTransactions.isEmpty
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
                        onRefresh: () async => _loadTransactions(),
                        child: EnhancedTransactionList(
                          transactions: _filteredTransactions,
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
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "expense_fab",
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
          _filterTransactions();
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
      _loadTransactions();
    });
  }

  void _showImportDialog() {
    showDialog(
      context: context,
      builder: (context) => const CSVImportWidget(),
    ).then((_) {
      _loadTransactions();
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
      builder: (context) => const AddExpenseModal(),
    ).then((_) {
      _loadTransactions();
    });
  }

  void _deleteTransaction(Transaction transaction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text(
          'Are you sure you want to delete "${transaction.description}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();

              final transactionProvider = Provider.of<TransactionProvider>(
                context,
                listen: false,
              );

              try {
                await transactionProvider.deleteTransaction(transaction.id);
                _loadTransactions();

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
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
