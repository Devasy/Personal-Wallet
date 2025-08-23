import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';
import '../widgets/transaction_list_item.dart';
import '../widgets/add_expense_modal.dart';
import '../widgets/csv_import_widget.dart';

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

    // Don't call setState here to avoid conflicts with Dismissible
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
      body: Consumer2<TransactionProvider, AccountProvider>(
        builder: (context, transactionProvider, accountProvider, child) {
          if (transactionProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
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

          if (_filteredTransactions.isEmpty && _searchQuery.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No transactions found',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try a different search term',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          if (_filteredTransactions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(
                    'No transactions yet',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first transaction to get started',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _navigateToAddTransaction,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Transaction'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _showImportDialog,
                    icon: const Icon(Icons.file_upload),
                    label: const Text('Import CSV'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _loadSampleData,
                    icon: const Icon(Icons.data_usage),
                    label: const Text('Load Sample Data'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _loadTransactions(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredTransactions.length,
              itemBuilder: (context, index) {
                final transaction = _filteredTransactions[index];
                final account = accountProvider.getAccountById(
                  transaction.accountId,
                );

                return Dismissible(
                  key: ValueKey(
                    '${transaction.id}_${transaction.timestamp.millisecondsSinceEpoch}',
                  ),
                  background: _buildSwipeBackground(
                    color: Colors.blue,
                    icon: Icons.edit,
                    alignment: Alignment.centerLeft,
                  ),
                  secondaryBackground: _buildSwipeBackground(
                    color: Colors.red,
                    icon: Icons.delete,
                    alignment: Alignment.centerRight,
                  ),
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      // Edit transaction
                      _editTransaction(transaction);
                      return false; // Don't dismiss
                    } else {
                      // Delete transaction
                      final shouldDelete = await _showDeleteConfirmation(
                        transaction,
                      );
                      if (shouldDelete) {
                        // Perform deletion without triggering immediate rebuild
                        final transactionProvider =
                            Provider.of<TransactionProvider>(
                              context,
                              listen: false,
                            );
                        try {
                          await transactionProvider.deleteTransaction(
                            transaction.id,
                          );
                          AppUtils.showSuccessSnackBar(
                            context,
                            'Transaction deleted successfully',
                          );
                        } catch (e) {
                          AppUtils.showErrorSnackBar(
                            context,
                            'Failed to delete transaction: $e',
                          );
                          return false; // Don't dismiss if deletion failed
                        }
                      }
                      return shouldDelete; // Only dismiss if actually deleted
                    }
                  },
                  child: TransactionListItem(
                    transaction: transaction,
                    account: account,
                    onTap: () => _showTransactionDetails(transaction),
                    onEdit: () => _editTransaction(transaction),
                    onDelete: () => _deleteTransaction(transaction),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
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
      autofocus: true,
    );
  }

  Widget _buildSwipeBackground({
    required Color color,
    required IconData icon,
    required Alignment alignment,
  }) {
    return Container(
      color: color,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Icon(icon, color: Colors.white, size: 32),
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
              'Amount: ${AppUtils.formatCurrency(transaction.convertedAmount)}',
            ),
            Text('Type: ${transaction.isDebit ? 'Expense' : 'Income'}'),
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
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _editTransaction(transaction);
            },
            child: const Text('Edit'),
          ),
        ],
      ),
    );
  }

  void _editTransaction(Transaction transaction) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EditTransactionModal(transaction: transaction),
    ).then((_) {
      // Refresh transactions after editing
      _loadTransactions();
    });
  }

  Future<bool> _showDeleteConfirmation(Transaction transaction) async {
    return await showDialog<bool>(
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
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _deleteTransaction(Transaction transaction) async {
    final shouldDelete = await _showDeleteConfirmation(transaction);
    if (shouldDelete) {
      final transactionProvider = Provider.of<TransactionProvider>(
        context,
        listen: false,
      );
      try {
        await transactionProvider.deleteTransaction(transaction.id);
        AppUtils.showSuccessSnackBar(
          context,
          'Transaction deleted successfully',
        );
      } catch (e) {
        AppUtils.showErrorSnackBar(context, 'Failed to delete transaction: $e');
      }
    }
  }

  Future<void> _navigateToAddTransaction() async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseModal(),
    );

    // Refresh the transactions list after adding
    _loadTransactions();
  }

  void _showImportDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const CSVImportWidget(),
    ).then((_) {
      // Refresh transactions after import
      _loadTransactions();
    });
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export CSV'),
        content: const Text(
          'CSV export functionality will be available in a future update.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// Edit Transaction Modal
class _EditTransactionModal extends StatefulWidget {
  final Transaction transaction;

  const _EditTransactionModal({required this.transaction});

  @override
  State<_EditTransactionModal> createState() => _EditTransactionModalState();
}

class _EditTransactionModalState extends State<_EditTransactionModal> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late TextEditingController _notesController;
  late TextEditingController _forWhomController;

  late String _selectedCategory;
  late String _selectedAccountId;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late bool _isExpense;
  bool _isLoading = false;

  final List<String> _expenseCategories = [
    'Food & Dining',
    'Transportation',
    'Shopping',
    'Entertainment',
    'Bills & Utilities',
    'Healthcare',
    'Education',
    'Travel',
    'Personal Care',
    'Gifts & Donations',
    'Business',
    'Others',
  ];

  final List<String> _incomeCategories = [
    'Salary',
    'Freelance',
    'Business',
    'Investment',
    'Gift',
    'Bonus',
    'Interest',
    'Refund',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    _amountController = TextEditingController(
      text: widget.transaction.convertedAmount.toString(),
    );
    _descriptionController = TextEditingController(
      text: widget.transaction.description,
    );
    _notesController = TextEditingController(
      text: widget.transaction.notes ?? '',
    );
    _forWhomController = TextEditingController(
      text: widget.transaction.forWhom ?? '',
    );

    _selectedCategory = widget.transaction.category;
    _selectedAccountId = widget.transaction.accountId;
    _selectedDate = DateTime(
      widget.transaction.timestamp.year,
      widget.transaction.timestamp.month,
      widget.transaction.timestamp.day,
    );
    _selectedTime = TimeOfDay(
      hour: widget.transaction.timestamp.hour,
      minute: widget.transaction.timestamp.minute,
    );
    _isExpense = widget.transaction.isDebit;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    _forWhomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        final bottomInset = MediaQuery.of(context).viewInsets.bottom;
        return ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: Material(
            color: Theme.of(context).colorScheme.surface,
            child: ListView(
              controller: scrollController,
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 8,
                bottom: bottomInset + 16,
              ),
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(context).dividerColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Edit Transaction',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),

                // Form content
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildAmountInput(),
                      const SizedBox(height: 16),
                      _buildDescriptionInput(),
                      const SizedBox(height: 16),
                      _buildCategorySelection(),
                      const SizedBox(height: 16),
                      _buildAccountSelection(),
                      const SizedBox(height: 16),
                      _buildDateTimeSelection(),
                      const SizedBox(height: 16),
                      _buildForWhomInput(),
                      const SizedBox(height: 16),
                      _buildNotesInput(),
                      const SizedBox(height: 24),
                      _buildUpdateButton(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAmountInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amount',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: TextFormField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              prefixText: '\$ ',
              hintText: '0.00',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
              prefixStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter an amount';
              }
              if (double.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
              if (double.parse(value) <= 0) {
                return 'Amount must be greater than 0';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: TextFormField(
            controller: _descriptionController,
            decoration: const InputDecoration(
              hintText: 'What was this for?',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            textCapitalization: TextCapitalization.sentences,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a description';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelection() {
    final categories = _isExpense ? _expenseCategories : _incomeCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: categories.contains(_selectedCategory)
              ? _selectedCategory
              : categories.first,
          isExpanded: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          ),
          items: categories.map((category) {
            return DropdownMenuItem(value: category, child: Text(category));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategory = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildAccountSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Account',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Consumer<AccountProvider>(
          builder: (context, accountProvider, child) {
            final accounts = accountProvider.accounts
                .where((account) => account.isActive)
                .toList();

            return DropdownButtonFormField<String>(
              value: _selectedAccountId,
              isExpanded: true,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
              ),
              items: accounts.map((account) {
                return DropdownMenuItem(
                  value: account.id,
                  child: Text(
                    '${account.name} - ${AppUtils.formatCurrency(account.balance)}',
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAccountId = value!;
                });
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildDateTimeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date & Time',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // Date picker
            Expanded(
              child: InkWell(
                onTap: _pickDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 20),
                      const SizedBox(width: 12),
                      Text(AppUtils.formatDate(_selectedDate)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Time picker
            Expanded(
              child: InkWell(
                onTap: _pickTime,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.access_time, size: 20),
                      const SizedBox(width: 12),
                      Text(_selectedTime.format(context)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildForWhomInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'For Whom',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: TextFormField(
            controller: _forWhomController,
            decoration: const InputDecoration(
              hintText: 'Who was this for?',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            textCapitalization: TextCapitalization.words,
          ),
        ),
      ],
    );
  }

  Widget _buildNotesInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notes (Optional)',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: TextFormField(
            controller: _notesController,
            decoration: const InputDecoration(
              hintText: 'Additional notes...',
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        onPressed: _isLoading ? null : _updateTransaction,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save),
        label: Text(_isLoading ? 'Updating...' : 'Update Transaction'),
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _updateTransaction() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final transactionProvider = Provider.of<TransactionProvider>(
        context,
        listen: false,
      );

      final DateTime combinedDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final updatedTransaction = widget.transaction.copyWith(
        description: _descriptionController.text.trim(),
        amount: double.parse(_amountController.text),
        convertedAmount: double.parse(_amountController.text),
        category: _selectedCategory,
        accountId: _selectedAccountId,
        forWhom: _forWhomController.text.trim().isEmpty
            ? null
            : _forWhomController.text.trim(),
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        timestamp: combinedDateTime,
        isDebit: _isExpense,
      );

      await transactionProvider.updateTransaction(updatedTransaction);

      if (mounted) {
        AppUtils.showSuccessSnackBar(
          context,
          'Transaction updated successfully!',
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showErrorSnackBar(context, 'Failed to update transaction: $e');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
