import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/account.dart';
import '../models/category.dart';
import '../core/providers/account_provider.dart';
import '../core/providers/transaction_provider.dart';
import '../utils/app_utils.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Form controllers
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _forWhomController = TextEditingController();
  final _notesController = TextEditingController();

  // Form state
  bool _isDebit = true; // true = expense, false = income
  String? _selectedAccountId;
  String _selectedCategory = '';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    // Set default account
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final accounts = await ref.read(accountNotifierProvider.future);
      if (accounts.isNotEmpty) {
        setState(() {
          _selectedAccountId = accounts.first.id;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    _forWhomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isDebit ? 'Add Expense' : 'Add Income'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _isLoading ? null : _saveTransaction,
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Consumer(
          builder: (context, ref, child) {
            final accountsAsync = ref.watch(accountNotifierProvider);

            return accountsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (accounts) {
                if (accounts.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.account_balance_wallet,
                          size: 64,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No accounts found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Please create an account first',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Transaction Type Toggle
                        _buildTransactionTypeToggle(),
                        const SizedBox(height: 24),

                        // Amount Field
                        _buildAmountField(),
                        const SizedBox(height: 16),

                        // Description Field
                        _buildDescriptionField(),
                        const SizedBox(height: 16),

                        // Category Selection
                        _buildCategoryField(),
                        const SizedBox(height: 16),

                        // Account Selection
                        _buildAccountField(accounts),
                        const SizedBox(height: 16),

                        // For Whom Field (optional)
                        _buildForWhomField(),
                        const SizedBox(height: 16),

                        // Date and Time
                        _buildDateTimeFields(),
                        const SizedBox(height: 16),

                        // Notes Field (optional)
                        _buildNotesField(),
                        const SizedBox(height: 32),

                        // Save Button
                        _buildSaveButton(),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildTransactionTypeToggle() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaction Type',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(
                  value: true,
                  label: Text('Expense'),
                  icon: Icon(Icons.remove_circle_outline),
                ),
                ButtonSegment<bool>(
                  value: false,
                  label: Text('Income'),
                  icon: Icon(Icons.add_circle_outline),
                ),
              ],
              selected: {_isDebit},
              onSelectionChanged: (Set<bool> newSelection) {
                setState(() {
                  _isDebit = newSelection.first;
                  _selectedCategory = ''; // Reset category when type changes
                });
                AppUtils.selectionHaptic();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          controller: _amountController,
          decoration: InputDecoration(
            labelText: 'Amount *',
            hintText: '0.00',
            prefixIcon: const Icon(Icons.attach_money),
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
          ],
          validator: AppUtils.validateAmount,
          onChanged: (_) => AppUtils.lightHaptic(),
        ),
      ),
    );
  }

  Widget _buildDescriptionField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Description *',
            hintText: 'What was this for?',
            prefixIcon: const Icon(Icons.description),
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          textCapitalization: TextCapitalization.sentences,
          validator: AppUtils.validateDescription,
          onChanged: (_) => AppUtils.lightHaptic(),
        ),
      ),
    );
  }

  Widget _buildCategoryField() {
    final categories = PredefinedCategories.getCategoriesForType(_isDebit);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category *', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory.isEmpty
                  ? null
                  : _selectedCategory,
              decoration: InputDecoration(
                hintText: 'Select a category',
                prefixIcon: const Icon(Icons.category),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
              ),
              items: categories.map((category) {
                return DropdownMenuItem<String>(
                  value: category.name,
                  child: Row(
                    children: [
                      Icon(AppUtils.getCategoryIcon(category.iconName)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(category.name)),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value ?? '';
                });
                AppUtils.selectionHaptic();
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select a category';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountField(List<Account> accounts) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Account *', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedAccountId,
              decoration: InputDecoration(
                hintText: 'Select an account',
                prefixIcon: const Icon(Icons.account_balance_wallet),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
              ),
              items: accounts.map((account) {
                return DropdownMenuItem<String>(
                  value: account.id,
                  child: Row(
                    children: [
                      Icon(AppUtils.getAccountTypeIcon(account.type.name)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(account.name),
                            Text(
                              AppUtils.formatCurrency(account.balance),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppUtils.getAmountColor(
                                      account.balance,
                                      false,
                                    ),
                                  ),
                            ),
                          ],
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
                AppUtils.selectionHaptic();
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select an account';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForWhomField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          controller: _forWhomController,
          decoration: InputDecoration(
            labelText: 'For Whom (Optional)',
            hintText: 'Who was this for?',
            prefixIcon: const Icon(Icons.person),
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => AppUtils.lightHaptic(),
        ),
      ),
    );
  }

  Widget _buildDateTimeFields() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Date & Time', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(AppUtils.formatDate(_selectedDate)),
                    subtitle: const Text('Date'),
                    onTap: _selectDate,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text(_selectedTime.format(context)),
                    subtitle: const Text('Time'),
                    onTap: _selectTime,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextFormField(
          controller: _notesController,
          decoration: InputDecoration(
            labelText: 'Notes (Optional)',
            hintText: 'Additional notes...',
            prefixIcon: const Icon(Icons.note),
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => AppUtils.lightHaptic(),
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        onPressed: _isLoading ? null : _saveTransaction,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.save),
        label: Text(_isLoading ? 'Saving...' : 'Save Transaction'),
      ),
    );
  }

  Future<void> _selectDate() async {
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
      AppUtils.selectionHaptic();
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
      AppUtils.selectionHaptic();
    }
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) {
      AppUtils.showErrorSnackBar(context, 'Please fill in all required fields');
      return;
    }

    if (_selectedAccountId == null) {
      AppUtils.showErrorSnackBar(context, 'Please select an account');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final transactionNotifier = ref.read(
        transactionNotifierProvider.notifier,
      );

      final DateTime combinedDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      await transactionNotifier.addTransaction(
        accountId: _selectedAccountId!,
        description: _descriptionController.text.trim(),
        amount: double.parse(_amountController.text),
        category: _selectedCategory,
        forWhom: _forWhomController.text.trim().isEmpty
            ? null
            : _forWhomController.text.trim(),
        isDebit: _isDebit,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        timestamp: combinedDateTime,
      );

      AppUtils.heavyHaptic();

      if (mounted) {
        AppUtils.showSuccessSnackBar(
          context,
          'Transaction saved successfully!',
        );
        Navigator.of(context).pop(true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        AppUtils.showErrorSnackBar(context, 'Failed to save transaction: $e');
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
