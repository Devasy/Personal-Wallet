import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/account_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/custom_options_provider.dart';
import '../models/transaction.dart';
import '../utils/app_utils.dart';

class AddExpenseModal extends StatefulWidget {
  final Transaction? transactionToEdit;

  const AddExpenseModal({super.key, this.transactionToEdit});

  @override
  State<AddExpenseModal> createState() => _AddExpenseModalState();
}

class _AddExpenseModalState extends State<AddExpenseModal> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();
  final _forWhomController = TextEditingController();

  String _selectedCategory = 'Food & Dining';
  String? _selectedAccountId;
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = false;
  bool _isExpense = true; // true for expense, false for income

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

    // Ensure custom options are loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final customOptionsProvider = Provider.of<CustomOptionsProvider>(
        context,
        listen: false,
      );
      customOptionsProvider.loadAllOptions();
    });

    if (widget.transactionToEdit != null) {
      _initializeFormForEdit();
    }
  }

  void _initializeFormForEdit() {
    final transaction = widget.transactionToEdit!;
    _amountController.text = transaction.amount.toString();
    _descriptionController.text = transaction.description;
    _notesController.text = transaction.notes ?? '';
    _forWhomController.text = transaction.forWhom ?? '';
    _selectedCategory = transaction.category;
    _selectedAccountId = transaction.accountId;
    _selectedDate = transaction.timestamp;
    _selectedTime = TimeOfDay.fromDateTime(transaction.timestamp);
    _isExpense = transaction.isDebit;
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
                        widget.transactionToEdit != null
                            ? 'Edit Transaction'
                            : 'Add Transaction',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),

                // Expense/Income toggle
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isExpense = true;
                              _selectedCategory = _expenseCategories.first;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: _isExpense
                                  ? Colors.red[100]
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.remove_circle,
                                  size: 18,
                                  color: _isExpense
                                      ? Colors.red[700]
                                      : Colors.grey[600],
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Expense',
                                  style: TextStyle(
                                    color: _isExpense
                                        ? Colors.red[700]
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isExpense = false;
                              _selectedCategory = _incomeCategories.first;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: !_isExpense
                                  ? Colors.green[100]
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(25),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_circle,
                                  size: 18,
                                  color: !_isExpense
                                      ? Colors.green[700]
                                      : Colors.grey[600],
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Income',
                                  style: TextStyle(
                                    color: !_isExpense
                                        ? Colors.green[700]
                                        : Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                      _buildSaveButton(),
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
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            hintText: _isExpense
                ? 'What did you spend on?'
                : 'What did you earn from?',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a description';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildCategorySelection() {
    return Consumer<CustomOptionsProvider>(
      builder: (context, customOptionsProvider, child) {
        // Get all active categories
        final allCategories = customOptionsProvider.getAllCategories();

        // Filter by expense/income type based on parent category
        final categories = allCategories.where((cat) {
          if (_isExpense) {
            // Expense categories (exclude Income type)
            return cat.parentCategory != 'Income';
          } else {
            // Income categories
            return cat.parentCategory == 'Income' ||
                [
                  'Salary',
                  'Freelance',
                  'Business',
                  'Investment',
                  'Gift',
                  'Bonus',
                  'Interest',
                  'Refund',
                ].contains(cat.name);
          }
        }).toList();

        // Ensure selected category is valid for current type
        if (categories.isNotEmpty &&
            !categories.any((cat) => cat.name == _selectedCategory)) {
          // Use first category if selected category not in filtered list
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _selectedCategory = categories.first.name;
              });
            }
          });
        }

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
            categories.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: const Text(
                      'No categories available',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : DropdownButtonFormField<String>(
                    value:
                        categories.any((cat) => cat.name == _selectedCategory)
                        ? _selectedCategory
                        : categories.first.name,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerLowest,
                    ),
                    items: categories.map((category) {
                      return DropdownMenuItem(
                        value: category.name,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (category.color != null)
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: category.color,
                                  shape: BoxShape.circle,
                                ),
                              )
                            else
                              Icon(_getCategoryIcon(category.name), size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                category.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedCategory = value;
                        });
                      }
                    },
                  ),
          ],
        );
      },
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

            if (accounts.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: const Text(
                  'No active accounts found. Please add an account first.',
                  style: TextStyle(color: Colors.orange),
                ),
              );
            }

            // Set default account if none selected
            if (_selectedAccountId == null && accounts.isNotEmpty) {
              _selectedAccountId = accounts.first.id;
            }

            return DropdownButtonFormField<String>(
              initialValue: _selectedAccountId,
              isExpanded: true,
              dropdownColor: Theme.of(context).colorScheme.surface,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
              ),
              items: accounts.map((account) {
                return DropdownMenuItem(
                  value: account.id,
                  child: Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Color(account.color),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${account.name} - ${AppUtils.formatCurrency(account.balance)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAccountId = value;
                });
              },
              validator: (value) {
                if (value == null) {
                  return 'Please select an account';
                }
                return null;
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
            const SizedBox(width: 12),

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
    return Consumer<CustomOptionsProvider>(
      builder: (context, customOptionsProvider, child) {
        final forWhomOptions = customOptionsProvider.getAllForWhomOptions();
        final currentValue = _forWhomController.text.trim();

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
            DropdownButtonFormField<String>(
              value: forWhomOptions.any((opt) => opt.name == currentValue)
                  ? currentValue
                  : null,
              decoration: InputDecoration(
                hintText: 'Select or type who this is for',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
              ),
              isExpanded: true,
              items: [
                // Add a "None" option
                const DropdownMenuItem<String>(
                  value: '',
                  child: Text('None', style: TextStyle(color: Colors.grey)),
                ),
                // Add all options
                ...forWhomOptions.map((option) {
                  return DropdownMenuItem<String>(
                    value: option.name,
                    child: Row(
                      children: [
                        if (option.color != null)
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: option.color,
                              shape: BoxShape.circle,
                            ),
                          )
                        else
                          const Icon(Icons.person, size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              onChanged: (value) {
                setState(() {
                  _forWhomController.text = value ?? '';
                });
              },
            ),
            const SizedBox(height: 8),
            // Add custom entry option
            TextButton.icon(
              onPressed: () => _showAddForWhomDialog(customOptionsProvider),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add new option'),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        );
      },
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
        TextFormField(
          controller: _notesController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Add any additional notes...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton(
        onPressed: _isLoading ? null : _saveTransaction,
        style: FilledButton.styleFrom(
          backgroundColor: _isExpense ? Colors.red[600] : Colors.green[600],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_isExpense ? Icons.remove_circle : Icons.add_circle),
                  const SizedBox(width: 8),
                  Text(
                    widget.transactionToEdit != null
                        ? 'Update ${_isExpense ? 'Expense' : 'Income'}'
                        : 'Add ${_isExpense ? 'Expense' : 'Income'}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food & Dining':
        return Icons.restaurant;
      case 'Transportation':
        return Icons.directions_car;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Entertainment':
        return Icons.movie;
      case 'Bills & Utilities':
        return Icons.receipt;
      case 'Healthcare':
        return Icons.local_hospital;
      case 'Education':
        return Icons.school;
      case 'Travel':
        return Icons.flight;
      case 'Personal Care':
        return Icons.face;
      case 'Gifts & Donations':
        return Icons.card_giftcard;
      case 'Business':
        return Icons.business;
      case 'Salary':
        return Icons.work;
      case 'Freelance':
        return Icons.laptop;
      case 'Investment':
        return Icons.trending_up;
      case 'Gift':
        return Icons.card_giftcard;
      case 'Bonus':
        return Icons.star;
      case 'Interest':
        return Icons.percent;
      case 'Refund':
        return Icons.refresh;
      default:
        return Icons.category;
    }
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  Future<void> _saveTransaction() async {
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
      final accountProvider = Provider.of<AccountProvider>(
        context,
        listen: false,
      );
      final customOptionsProvider = Provider.of<CustomOptionsProvider>(
        context,
        listen: false,
      );

      final amount = double.parse(_amountController.text);
      final dateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      // Get entity IDs for dual-write
      final categoryEntity = customOptionsProvider.getCategoryByName(
        _selectedCategory,
      );
      final forWhomText = _forWhomController.text.trim();
      final forWhomEntity = forWhomText.isEmpty
          ? null
          : customOptionsProvider.getForWhomByName(forWhomText);

      if (widget.transactionToEdit != null) {
        // Update existing transaction
        final account = accountProvider.getAccountById(_selectedAccountId!);
        final accountCurrency = account?.currencyCode ?? 'USD';

        final updatedTransaction = widget.transactionToEdit!.copyWith(
          accountId: _selectedAccountId!,
          description: _descriptionController.text.trim(),
          amount: amount,
          originalCurrency: accountCurrency,
          convertedAmount: amount,
          category: _selectedCategory,
          categoryId: categoryEntity?.id,
          forWhom: forWhomText.isEmpty ? null : forWhomText,
          forWhomId: forWhomEntity?.id,
          isDebit: _isExpense,
          timestamp: dateTime,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );

        await transactionProvider.updateTransaction(updatedTransaction);
      } else {
        // Add new transaction
        await transactionProvider.addTransaction(
          accountId: _selectedAccountId!,
          description: _descriptionController.text.trim(),
          amount: amount,
          category: _selectedCategory,
          categoryId: categoryEntity?.id,
          forWhom: forWhomText.isEmpty ? null : forWhomText,
          forWhomId: forWhomEntity?.id,
          isDebit: _isExpense,
          timestamp: dateTime,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );
      }

      // Provide haptic feedback
      HapticFeedback.mediumImpact();

      if (mounted) {
        Navigator.of(context).pop(true); // Return true to indicate success
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.transactionToEdit != null
                  ? '${_isExpense ? 'Expense' : 'Income'} updated successfully!'
                  : '${_isExpense ? 'Expense' : 'Income'} added successfully!',
            ),
            backgroundColor: _isExpense ? Colors.red[600] : Colors.green[600],
            behavior: SnackBarBehavior.floating,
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
            content: Text('Failed to save transaction: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showAddForWhomDialog(CustomOptionsProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add "For Whom" Option'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Option name',
            hintText: 'e.g., Partner, Kids, Pet',
          ),
          textCapitalization: TextCapitalization.words,
          onSubmitted: (_) {
            if (controller.text.trim().isNotEmpty) {
              Navigator.pop(context);
              _addForWhomOptionAndSelect(provider, controller.text.trim());
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(context);
                _addForWhomOptionAndSelect(provider, controller.text.trim());
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _addForWhomOptionAndSelect(
    CustomOptionsProvider provider,
    String optionName,
  ) {
    provider
        .addCustomForWhomOption(optionName)
        .then((_) {
          setState(() {
            _forWhomController.text = optionName;
          });
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Option "$optionName" added')));
        })
        .catchError((error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $error'),
              backgroundColor: Colors.red,
            ),
          );
        });
  }
}
