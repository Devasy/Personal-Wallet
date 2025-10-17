import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';
import '../widgets/add_expense_modal.dart';
import '../widgets/csv_export_widget.dart';
import '../widgets/smart_animated_fab.dart';
import 'expense_screen.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAccounts();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _loadAccounts() {
    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );
    accountProvider.loadAccounts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'cleanup') {
                _showCleanupDialog();
              } else if (value == 'export') {
                _showExportDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Export Data'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'cleanup',
                child: Row(
                  children: [
                    Icon(Icons.cleaning_services),
                    SizedBox(width: 8),
                    Text('Cleanup Database'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer2<AccountProvider, TransactionProvider>(
        builder: (context, accountProvider, transactionProvider, child) {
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

          final accounts = accountProvider.accounts;

          if (accounts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No accounts yet',
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add your first account to get started',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => _showAddAccountDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Account'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _loadAccounts(),
            child: Column(
              children: [
                // Total Balance Card
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total Balance',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppUtils.formatCurrency(
                                accountProvider.totalBalance,
                              ),
                              style: Theme.of(context).textTheme.headlineMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.account_balance_wallet,
                        size: 48,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ],
                  ),
                ),

                // Accounts List
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: accounts.length,
                    itemBuilder: (context, index) {
                      final account = accounts[index];
                      return _buildAccountCard(account, transactionProvider);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: SmartAnimatedFAB(
        scrollController: _scrollController,
        onPressed: () => _showAddAccountDialog(),
        icon: const Icon(Icons.add),
        label: 'Add Account',
        heroTag: "accounts_fab",
      ),
    );
  }

  Widget _buildAccountCard(
    Account account,
    TransactionProvider transactionProvider,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showAccountDetails(account),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Account Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Color(account.color),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getAccountIcon(account.type),
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),

              // Account Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            account.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (!account.isActive)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Inactive',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getAccountTypeString(account.type),
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppUtils.formatAccountCurrency(
                              account.balance,
                              account.currencyCode,
                            ),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: account.balance >= 0
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                        Text(
                          account.currencyCode,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action Menu
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      _showEditAccountDialog(account);
                      break;
                    case 'toggle':
                      _toggleAccountStatus(account);
                      break;
                    case 'delete':
                      _showDeleteAccountDialog(account);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit),
                      title: Text('Edit'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: 'toggle',
                    child: ListTile(
                      leading: Icon(
                        account.isActive
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      title: Text(account.isActive ? 'Deactivate' : 'Activate'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: ListTile(
                      leading: Icon(Icons.delete, color: Colors.red),
                      title: Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getAccountIcon(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return Icons.money;
      case AccountType.checking:
        return Icons.account_balance;
      case AccountType.savings:
        return Icons.savings;
      case AccountType.creditCard:
        return Icons.credit_card;
      case AccountType.investment:
        return Icons.trending_up;
      case AccountType.debt:
        return Icons.account_balance_wallet;
    }
  }

  String _getAccountTypeString(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.checking:
        return 'Checking Account';
      case AccountType.savings:
        return 'Savings Account';
      case AccountType.creditCard:
        return 'Credit Card';
      case AccountType.investment:
        return 'Investment';
      case AccountType.debt:
        return 'Debt Account';
    }
  }

  void _showCleanupDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cleanup Database'),
          content: const Text(
            'This will remove duplicate accounts and transactions. This action cannot be undone. Do you want to continue?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _performCleanup();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Cleanup'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _performCleanup() async {
    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );

    try {
      await accountProvider.removeDuplicateAccounts();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Database cleanup completed successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cleanup failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddAccountDialog() {
    showDialog(context: context, builder: (context) => _AddAccountDialog());
  }

  void _showExportDialog() {
    showDialog(context: context, builder: (context) => const CSVExportWidget());
  }

  void _showEditAccountDialog(Account account) {
    showDialog(
      context: context,
      builder: (context) => _AddAccountDialog(account: account),
    );
  }

  void _showAccountDetails(Account account) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _AccountDetailsScreen(account: account),
      ),
    );
  }

  Future<void> _toggleAccountStatus(Account account) async {
    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );

    try {
      final updatedAccount = account.copyWith(isActive: !account.isActive);
      await accountProvider.updateAccount(updatedAccount);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              account.isActive ? 'Account deactivated' : 'Account activated',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update account: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _showDeleteAccountDialog(Account account) async {
    // Get providers before any async operations
    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: Text(
          'Are you sure you want to delete "${account.name}"? This action cannot be undone.',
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
    );

    if (confirmed == true) {
      try {
        await accountProvider.deleteAccount(account.id);

        if (mounted) {
          scaffoldMessenger.showSnackBar(
            const SnackBar(content: Text('Account deleted successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          scaffoldMessenger.showSnackBar(
            SnackBar(
              content: Text('Failed to delete account: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

// Add Account Dialog
class _AddAccountDialog extends StatefulWidget {
  final Account? account;

  const _AddAccountDialog({this.account});

  @override
  State<_AddAccountDialog> createState() => _AddAccountDialogState();
}

class _AddAccountDialogState extends State<_AddAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();

  AccountType _selectedType = AccountType.cash;
  String _selectedCurrency = 'USD';
  Color _selectedColor = Colors.blue;
  bool _isDebt = false;
  bool _isLoading = false;

  final List<Color> _colors = [
    Colors.blue,
    Colors.green,
    Colors.red,
    Colors.purple,
    Colors.orange,
    Colors.teal,
    Colors.pink,
    Colors.indigo,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.account != null) {
      _nameController.text = widget.account!.name;
      _balanceController.text = widget.account!.balance.toString();
      _selectedType = widget.account!.type;
      _selectedCurrency = widget.account!.currencyCode;
      _selectedColor = Color(widget.account!.color);
      _isDebt = widget.account!.isDebt;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.account == null ? 'Add Account' : 'Edit Account'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Account Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Account Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter an account name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Account Type
              DropdownButtonFormField<AccountType>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Account Type',
                  border: OutlineInputBorder(),
                ),
                items: AccountType.values.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(_getAccountTypeString(type)),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Initial/Current Balance
              TextFormField(
                controller: _balanceController,
                decoration: InputDecoration(
                  labelText: widget.account == null
                      ? 'Initial Balance'
                      : 'Current Balance',
                  border: const OutlineInputBorder(),
                  prefixText: '\$ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a balance';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Currency (for future use)
              DropdownButtonFormField<String>(
                initialValue: _selectedCurrency,
                decoration: const InputDecoration(
                  labelText: 'Currency',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'USD', child: Text('USD (\$)')),
                  DropdownMenuItem(value: 'EUR', child: Text('EUR (€)')),
                  DropdownMenuItem(value: 'GBP', child: Text('GBP (£)')),
                  DropdownMenuItem(value: 'INR', child: Text('INR (₹)')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedCurrency = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Color Selection
              const Text('Choose Color:'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: _colors.map((color) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedColor = color;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: _selectedColor == color
                            ? Border.all(color: Colors.black, width: 3)
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Debt checkbox
              CheckboxListTile(
                title: const Text('This is a debt account'),
                value: _isDebt,
                onChanged: (value) {
                  setState(() {
                    _isDebt = value ?? false;
                  });
                },
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isLoading ? null : _saveAccount,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.account == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }

  String _getAccountTypeString(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.checking:
        return 'Checking Account';
      case AccountType.savings:
        return 'Savings Account';
      case AccountType.creditCard:
        return 'Credit Card';
      case AccountType.investment:
        return 'Investment';
      case AccountType.debt:
        return 'Debt Account';
    }
  }

  Future<void> _saveAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );

    try {
      final balance = double.parse(_balanceController.text);

      if (widget.account == null) {
        // Add new account
        await accountProvider.addAccount(
          name: _nameController.text.trim(),
          type: _selectedType,
          initialBalance: balance,
          currencyCode: _selectedCurrency,
          color: _selectedColor.toARGB32(),
          isDebt: _isDebt,
        );
      } else {
        // Update existing account
        final updatedAccount = widget.account!.copyWith(
          name: _nameController.text.trim(),
          type: _selectedType,
          balance: balance,
          currencyCode: _selectedCurrency,
          color: _selectedColor.toARGB32(),
          isDebt: _isDebt,
        );

        await accountProvider.updateAccount(updatedAccount);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.account == null
                  ? 'Account added successfully'
                  : 'Account updated successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save account: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

// Account balance timeframe enum
enum AccountBalanceTimeframe { oneMonth, threeMonths, sixMonths, allTime }

// Account Details Screen
class _AccountDetailsScreen extends StatefulWidget {
  final Account account;

  const _AccountDetailsScreen({required this.account});

  @override
  State<_AccountDetailsScreen> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<_AccountDetailsScreen> {
  List<Transaction> _accountTransactions = [];
  bool _isLoading = true;
  AccountBalanceTimeframe _selectedTimeframe = AccountBalanceTimeframe.allTime;

  @override
  void initState() {
    super.initState();
    _loadAccountTransactions();
  }

  Future<void> _loadAccountTransactions() async {
    setState(() => _isLoading = true);

    try {
      final transactionProvider = Provider.of<TransactionProvider>(
        context,
        listen: false,
      );

      await transactionProvider.loadTransactions(
        accountId: widget.account.id,
        limit: 50,
      );

      if (mounted) {
        setState(() {
          // Filter transactions for this specific account
          _accountTransactions = transactionProvider.transactions
              .where(
                (transaction) => transaction.accountId == widget.account.id,
              )
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.account.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditAccountDialog(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAccountTransactions,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Color(widget.account.color),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              _getAccountIcon(widget.account.type),
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.account.name,
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                                Text(
                                  _getAccountTypeString(widget.account.type),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        'Current Balance',
                        _formatCurrencyWithSymbol(widget.account.balance),
                        isBalance: true,
                      ),
                      _buildInfoRow('Currency', widget.account.currencyCode),
                      _buildInfoRow(
                        'Status',
                        widget.account.isActive ? 'Active' : 'Inactive',
                      ),
                      if (widget.account.isDebt)
                        _buildInfoRow('Type', 'Debt Account'),
                      _buildInfoRow(
                        'Created',
                        AppUtils.formatDate(widget.account.createdAt),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Balance Chart Card with timeframe filters
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Balance Over Time',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          // Timeframe filter buttons
                          Row(
                            children: [
                              _buildTimeframeButton(
                                '1M',
                                AccountBalanceTimeframe.oneMonth,
                              ),
                              const SizedBox(width: 4),
                              _buildTimeframeButton(
                                '3M',
                                AccountBalanceTimeframe.threeMonths,
                              ),
                              const SizedBox(width: 4),
                              _buildTimeframeButton(
                                '6M',
                                AccountBalanceTimeframe.sixMonths,
                              ),
                              const SizedBox(width: 4),
                              _buildTimeframeButton(
                                'All',
                                AccountBalanceTimeframe.allTime,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(height: 200, child: _buildBalanceChart()),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Account Statistics Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account Statistics',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Total Transactions',
                              _accountTransactions.length.toString(),
                              Icons.receipt_long,
                              Colors.blue,
                              onTap: _viewAllTransactions,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              'This Month',
                              _getThisMonthTransactionCountText(),
                              Icons.calendar_month,
                              Colors.green,
                              onTap: _viewThisMonthTransactions,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Monthly Avg',
                              _getAverageMonthlyTransactions(),
                              Icons.trending_up,
                              Colors.orange,
                              onTap: _viewAllTransactions,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildStatCard(
                              'Account Age',
                              _getAccountAge(),
                              Icons.access_time,
                              Colors.purple,
                              onTap: _viewAllTransactions,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Recent Transactions
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Transactions',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          if (_accountTransactions.isNotEmpty)
                            TextButton(
                              onPressed: () => _viewAllTransactions(),
                              child: const Text('View All'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_isLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (_accountTransactions.isEmpty)
                        const SizedBox(
                          height: 100,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.receipt_long,
                                  size: 32,
                                  color: Colors.grey,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'No transactions yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _accountTransactions.take(5).length,
                          separatorBuilder: (context, index) => const Divider(),
                          itemBuilder: (context, index) {
                            final transaction = _accountTransactions[index];
                            return ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                child: Icon(
                                  AppUtils.getCategoryIcon(
                                    transaction.category
                                        .toLowerCase()
                                        .replaceAll(' ', '_'),
                                  ),
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                ),
                              ),
                              title: Text(transaction.description),
                              subtitle: Text(
                                '${transaction.category} • ${AppUtils.formatDateTime(transaction.timestamp)}',
                              ),
                              trailing: Text(
                                '${transaction.isDebit ? '-' : '+'}${AppUtils.formatAccountCurrency(transaction.amount, widget.account.currencyCode)}',
                                style: TextStyle(
                                  color: AppUtils.getAmountColor(
                                    transaction.convertedAmount,
                                    transaction.isDebit,
                                  ),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              contentPadding: EdgeInsets.zero,
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "account_details_fab",
        onPressed: () => _addTransactionToAccount(),
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction'),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBalance = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: isBalance
                  ? TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppUtils.getAmountColor(
                        widget.account.balance,
                        false,
                      ),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  int _getThisMonthTransactionCount() {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 1);
    final nextMonth = DateTime(now.year, now.month + 1, 1);

    return _accountTransactions.where((transaction) {
      return transaction.timestamp.isAfter(thisMonth) &&
          transaction.timestamp.isBefore(nextMonth);
    }).length;
  }

  String _getThisMonthTransactionCountText() {
    final count = _getThisMonthTransactionCount();
    return count == 1 ? '1' : count.toString();
  }

  String _getAverageMonthlyTransactions() {
    if (_accountTransactions.isEmpty) return '0';

    final sortedTransactions = List<Transaction>.from(_accountTransactions)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final firstTransaction = sortedTransactions.first.timestamp;
    final lastTransaction = sortedTransactions.last.timestamp;

    final monthDifference =
        ((lastTransaction.year - firstTransaction.year) * 12) +
        (lastTransaction.month - firstTransaction.month) +
        1;

    if (monthDifference <= 0) return _accountTransactions.length.toString();

    final average = _accountTransactions.length / monthDifference;
    return average.toStringAsFixed(1);
  }

  String _getAccountAge() {
    if (_accountTransactions.isEmpty) return 'New Account';

    final sortedTransactions = List<Transaction>.from(_accountTransactions)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    final firstTransaction = sortedTransactions.first.timestamp;
    final now = DateTime.now();

    final difference = now.difference(firstTransaction);
    final days = difference.inDays;

    if (days < 30) {
      return '$days days';
    } else if (days < 365) {
      final months = (days / 30).round();
      return '$months month${months == 1 ? '' : 's'}';
    } else {
      final years = (days / 365).round();
      return '$years year${years == 1 ? '' : 's'}';
    }
  }

  void _showEditAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => _AddAccountDialog(account: widget.account),
    ).then((_) {
      // Refresh the screen after editing
      setState(() {});
    });
  }

  void _viewAllTransactions() {
    // Navigate to transactions screen with this account filter
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExpenseScreen(
          accountId: widget.account.id,
          accountName: widget.account.name,
        ),
      ),
    );
  }

  void _viewThisMonthTransactions() {
    // For now, navigate to all transactions - could be enhanced to filter by date
    _viewAllTransactions();
  }

  void _addTransactionToAccount() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddExpenseModal(),
    ).then((_) {
      // Refresh transactions after adding
      _loadAccountTransactions();
    });
  }

  Widget _buildTimeframeButton(
    String label,
    AccountBalanceTimeframe timeframe,
  ) {
    final isSelected = _selectedTimeframe == timeframe;
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedTimeframe = timeframe;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? colorScheme.onPrimary
                : colorScheme.onSurface.withValues(alpha: 0.8),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceChart() {
    if (_accountTransactions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart, size: 48, color: Colors.grey),
            const SizedBox(height: 8),
            Text(
              'No transaction data for chart',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    // Filter transactions based on selected timeframe
    final now = DateTime.now();
    DateTime? startDate;

    switch (_selectedTimeframe) {
      case AccountBalanceTimeframe.oneMonth:
        startDate = DateTime(now.year, now.month - 1, now.day);
        break;
      case AccountBalanceTimeframe.threeMonths:
        startDate = DateTime(now.year, now.month - 3, now.day);
        break;
      case AccountBalanceTimeframe.sixMonths:
        startDate = DateTime(now.year, now.month - 6, now.day);
        break;
      case AccountBalanceTimeframe.allTime:
        startDate = null;
        break;
    }

    // Filter transactions by timeframe
    final filteredTransactions = startDate != null
        ? _accountTransactions
              .where((t) => t.timestamp.isAfter(startDate!))
              .toList()
        : _accountTransactions;

    if (filteredTransactions.isEmpty) {
      return Center(
        child: Text(
          'No transactions in this period',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Calculate balance over time points with filtered transactions
    final balancePoints = _calculateBalanceOverTimeFiltered(
      filteredTransactions,
    );

    if (balancePoints.isEmpty) {
      return Center(
        child: Text(
          'Insufficient data for chart',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Smooth data if too many points
    final smoothedPoints = _smoothBalancePoints(balancePoints);

    if (smoothedPoints.isEmpty) {
      return Center(
        child: Text(
          'Insufficient data for chart',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Find min and max values for scaling
    final balances = smoothedPoints.map((p) => p.y).toList();
    final minBalance = balances.reduce((a, b) => a < b ? a : b);
    final maxBalance = balances.reduce((a, b) => a > b ? a : b);
    final balanceRange = maxBalance - minBalance;

    // Calculate date range from smoothed points (X values are days since start)
    final minX = smoothedPoints.map((p) => p.x).reduce((a, b) => a < b ? a : b);
    final maxX = smoothedPoints.map((p) => p.x).reduce((a, b) => a > b ? a : b);
    final totalDays = maxX - minX;

    // Get transaction dates for labeling
    final transactionDates = _getTransactionDates();
    final firstDate = transactionDates.isNotEmpty
        ? transactionDates.first
        : DateTime.now();

    final chartColor = Color(widget.account.color);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: balanceRange > 0 ? balanceRange / 4 : 100,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.withValues(alpha: 0.15),
              strokeWidth: 1,
              dashArray: [5, 5],
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: _getAccountChartInterval(totalDays),
              getTitlesWidget: (value, meta) {
                // value is days since start
                final daysSinceStart = value.toInt();
                final targetDate = firstDate.add(
                  Duration(days: daysSinceStart),
                );

                return SideTitleWidget(
                  space: 8,
                  meta: meta,
                  child: Text(
                    DateFormat('MMM').format(targetDate),
                    style: TextStyle(color: Colors.grey[600], fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: balanceRange > 0 ? balanceRange / 3 : 100,
              reservedSize: 60,
              getTitlesWidget: (value, meta) {
                return SideTitleWidget(
                  space: 8,
                  meta: meta,
                  child: Text(
                    _formatCurrencyWithSymbol(value),
                    style: TextStyle(color: Colors.grey[600], fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: minX,
        maxX: maxX,
        minY: minBalance - (balanceRange * 0.1),
        maxY: maxBalance + (balanceRange * 0.1),
        lineBarsData: [
          LineChartBarData(
            spots: smoothedPoints,
            isCurved: true,
            curveSmoothness: 0.35,
            preventCurveOverShooting: true,
            color: chartColor,
            barWidth: 3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: smoothedPoints.length <= 30,
              getDotPainter: (spot, percent, barData, index) {
                final isEdge = index == 0 || index == smoothedPoints.length - 1;
                return FlDotCirclePainter(
                  radius: isEdge ? 5 : 3,
                  color: chartColor,
                  strokeWidth: isEdge ? 2.5 : 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  chartColor.withValues(alpha: 0.3),
                  chartColor.withValues(alpha: 0.15),
                  chartColor.withValues(alpha: 0.05),
                  chartColor.withValues(alpha: 0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.0, 0.4, 0.75, 1.0],
              ),
            ),
            shadow: Shadow(
              color: chartColor.withValues(alpha: 0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (touchedSpot) => Colors.black87,
            tooltipBorder: BorderSide.none,
            tooltipMargin: 8,
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
              return touchedBarSpots.map((barSpot) {
                // barSpot.x is days since start, calculate the actual date
                final daysSinceStart = barSpot.x.toInt();
                final date = firstDate.add(Duration(days: daysSinceStart));

                return LineTooltipItem(
                  '${DateFormat('MMM dd, yyyy').format(date)}\n${_formatCurrencyWithSymbol(barSpot.y)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  /// Smooths balance points for better visualization when there are too many points
  List<FlSpot> _smoothBalancePoints(List<FlSpot> points) {
    // If less than 30 points, no smoothing needed
    if (points.length <= 30) {
      return points;
    }

    // For 30-90 points, sample every 2nd point
    if (points.length <= 90) {
      List<FlSpot> smoothed = [];
      for (int i = 0; i < points.length; i += 2) {
        smoothed.add(points[i]);
      }
      // Always include the last point
      if (points.length % 2 != 1) {
        smoothed.add(points.last);
      }
      return smoothed;
    }

    // For 90-180 points, sample every 3rd point
    if (points.length <= 180) {
      List<FlSpot> smoothed = [];
      for (int i = 0; i < points.length; i += 3) {
        smoothed.add(points[i]);
      }
      // Always include the last point
      if ((points.length - 1) % 3 != 0) {
        smoothed.add(points.last);
      }
      return smoothed;
    }

    // For more than 180 points, sample every 4th point
    List<FlSpot> smoothed = [];
    for (int i = 0; i < points.length; i += 4) {
      smoothed.add(points[i]);
    }
    // Always include the last point
    if ((points.length - 1) % 4 != 0) {
      smoothed.add(points.last);
    }
    return smoothed;
  }

  /// Calculate appropriate interval for date-based X-axis in account charts
  double _getAccountChartInterval(double totalDays) {
    // For short periods, show labels more frequently
    if (totalDays <= 7) return 1; // Daily
    if (totalDays <= 30) return 7; // Weekly
    if (totalDays <= 90) return 15; // Bi-weekly
    if (totalDays <= 180) return 30; // Monthly
    return 60; // Bi-monthly for longer periods
  }

  List<FlSpot> _calculateBalanceOverTime() {
    return _calculateBalanceOverTimeFiltered(_accountTransactions);
  }

  List<FlSpot> _calculateBalanceOverTimeFiltered(
    List<Transaction> transactions,
  ) {
    if (transactions.isEmpty) return [];

    // Sort filtered transactions by date
    final sortedFilteredTransactions = List<Transaction>.from(transactions)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // To get accurate balance at start of period, we need to work backwards
    // from current balance through ALL transactions that happened after the filtered period
    double currentBalance = widget.account.balance;

    // Get all transactions sorted by date
    final allTransactions = List<Transaction>.from(_accountTransactions)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Work backwards from current to the start of the filtered period
    for (int i = allTransactions.length - 1; i >= 0; i--) {
      final transaction = allTransactions[i];

      // Stop when we reach the filtered period
      if (transaction.timestamp.isBefore(
        sortedFilteredTransactions.first.timestamp,
      )) {
        break;
      }

      // Reverse the transaction to get previous balance
      if (transaction.isDebit) {
        currentBalance += transaction.amount; // Reverse debit
      } else {
        currentBalance -= transaction.amount; // Reverse credit
      }
    }

    // Now we have the balance at the start of filtered period
    // Build forward through filtered transactions
    List<double> balanceHistory = [];
    List<DateTime> dateHistory = [];

    // Start with balance at beginning of period
    double runningBalance = currentBalance;
    balanceHistory.add(runningBalance);
    dateHistory.add(sortedFilteredTransactions.first.timestamp);

    // Apply each filtered transaction going forward
    for (final transaction in sortedFilteredTransactions) {
      // Apply the transaction
      if (transaction.isDebit) {
        runningBalance -= transaction.amount;
      } else {
        runningBalance += transaction.amount;
      }

      balanceHistory.add(runningBalance);
      dateHistory.add(transaction.timestamp);
    }

    // Add current balance at "now" if last transaction wasn't today
    final now = DateTime.now();
    final lastTransactionDate = dateHistory.last;
    if (lastTransactionDate.difference(now).inDays.abs() > 0) {
      balanceHistory.add(widget.account.balance);
      dateHistory.add(now);
    }

    // Get the first date for calculating days since start
    if (dateHistory.isEmpty) return [];
    final firstDate = dateHistory.first;

    // Convert to chart points using date-based X values
    List<FlSpot> points = [];
    for (int i = 0; i < balanceHistory.length; i++) {
      final daysSinceStart = dateHistory[i]
          .difference(firstDate)
          .inDays
          .toDouble();
      points.add(FlSpot(daysSinceStart, balanceHistory[i]));
    }

    return points;
  }

  // Helper method to get dates for chart labels
  List<DateTime> _getTransactionDates() {
    if (_accountTransactions.isEmpty) return [];

    final sortedTransactions = List<Transaction>.from(_accountTransactions)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    // Add one extra date point for the initial balance (before first transaction)
    List<DateTime> dates = [];

    if (sortedTransactions.isNotEmpty) {
      // Add a point before the first transaction for initial balance
      final firstTransactionDate = sortedTransactions.first.timestamp;
      final initialDate = firstTransactionDate.subtract(
        const Duration(days: 1),
      );
      dates.add(initialDate);

      // Add all transaction dates
      dates.addAll(sortedTransactions.map((t) => t.timestamp));
    }

    return dates;
  }

  // Format currency with the account's currency symbol
  String _formatCurrencyWithSymbol(double amount) {
    final currency = widget.account.currencyCode;
    final formattedAmount = amount.abs().toStringAsFixed(2);

    // Add thousand separators
    final parts = formattedAmount.split('.');
    parts[0] = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    final finalAmount = parts.join('.');

    switch (currency) {
      case 'INR':
        return '₹$finalAmount';
      case 'USD':
        return '\$$finalAmount';
      case 'EUR':
        return '€$finalAmount';
      case 'GBP':
        return '£$finalAmount';
      default:
        return '$currency $finalAmount';
    }
  }

  IconData _getAccountIcon(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return Icons.money;
      case AccountType.checking:
        return Icons.account_balance;
      case AccountType.savings:
        return Icons.savings;
      case AccountType.creditCard:
        return Icons.credit_card;
      case AccountType.investment:
        return Icons.trending_up;
      case AccountType.debt:
        return Icons.account_balance_wallet;
    }
  }

  String _getAccountTypeString(AccountType type) {
    switch (type) {
      case AccountType.cash:
        return 'Cash';
      case AccountType.checking:
        return 'Checking Account';
      case AccountType.savings:
        return 'Savings Account';
      case AccountType.creditCard:
        return 'Credit Card';
      case AccountType.investment:
        return 'Investment';
      case AccountType.debt:
        return 'Debt Account';
    }
  }
}
