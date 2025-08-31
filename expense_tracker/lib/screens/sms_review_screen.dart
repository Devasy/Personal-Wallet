import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/parsed_transaction.dart';
import '../models/sms_message.dart';
import '../models/bank_sms_pattern.dart';
import '../services/sms_service.dart';
import '../providers/transaction_provider.dart';
import '../providers/account_provider.dart';

class SmsReviewScreen extends StatefulWidget {
  const SmsReviewScreen({super.key});

  @override
  State<SmsReviewScreen> createState() => _SmsReviewScreenState();
}

class _SmsReviewScreenState extends State<SmsReviewScreen> {
  final SmsService _smsService = SmsService();

  bool _isLoading = true;
  List<ParsedTransaction> _parsedTransactions = [];
  List<SmsMessage> _recentSms = [];
  Set<String> _selectedTransactions = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({int? daysBack, bool forceAll = false}) async {
    setState(() => _isLoading = true);

    try {
      // Load recent SMS messages and parse them
      final recentSms = await _smsService.getRecentBankSms(
        limit: forceAll ? null : 50,
        daysBack: daysBack,
      );
      final parsed = _smsService.parseMessages(recentSms);

      setState(() {
        _recentSms = recentSms;
        _parsedTransactions = parsed;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to load SMS data: $e');
    }
  }

  Future<void> _processNewSms() async {
    setState(() => _isLoading = true);

    try {
      final newTransactions = await _smsService.processNewSmsMessages();

      setState(() {
        _parsedTransactions.insertAll(0, newTransactions);
        _isLoading = false;
      });

      _showSuccess('Found ${newTransactions.length} new transactions');
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to process new SMS: $e');
    }
  }

  Future<void> _processAllHistoricalSms() async {
    setState(() => _isLoading = true);

    try {
      // Reset processing state to allow processing all historical messages
      await _smsService.resetLastProcessedTime();

      final allTransactions = await _smsService.processAllSmsMessages();

      setState(() {
        _parsedTransactions = allTransactions;
        _isLoading = false;
      });

      _showSuccess(
        'Found ${allTransactions.length} transactions from all SMS history',
      );
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to process historical SMS: $e');
    }
  }

  Future<void> _processLastYearSms() async {
    setState(() => _isLoading = true);

    try {
      final yearTransactions = await _smsService.processAllSmsMessages(
        daysBack: 365,
      );

      setState(() {
        _parsedTransactions = yearTransactions;
        _isLoading = false;
      });

      _showSuccess(
        'Found ${yearTransactions.length} transactions from last year',
      );
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to process last year SMS: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Review'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/sms-settings');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: _parsedTransactions.isEmpty
                      ? _buildEmptyState()
                      : _buildTransactionList(),
                ),
              ],
            ),
      floatingActionButton: _parsedTransactions.isNotEmpty
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FloatingActionButton(
                  heroTag: 'scan',
                  onPressed: _processNewSms,
                  child: const Icon(Icons.sms),
                ),
                const SizedBox(height: 8),
                if (_selectedTransactions.isNotEmpty)
                  FloatingActionButton.extended(
                    heroTag: 'add',
                    onPressed: _addSelectedTransactions,
                    icon: const Icon(Icons.add),
                    label: Text('Add ${_selectedTransactions.length}'),
                  ),
              ],
            )
          : FloatingActionButton(
              heroTag: "sms_scan",
              onPressed: _processNewSms,
              child: const Icon(Icons.sms),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_parsedTransactions.length} Parsed Transactions',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'From ${_recentSms.length} SMS messages',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (_parsedTransactions.isNotEmpty)
                Row(
                  children: [
                    TextButton(
                      onPressed: _selectAll,
                      child: const Text('Select All'),
                    ),
                    TextButton(
                      onPressed: _clearSelection,
                      child: const Text('Clear'),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8),
          // Historical SMS processing buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _processNewSms,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('New SMS'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _processLastYearSms,
                  icon: const Icon(Icons.history, size: 16),
                  label: const Text('Last Year'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _processAllHistoricalSms,
                  icon: const Icon(Icons.all_inclusive, size: 16),
                  label: const Text('All History'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.message_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No SMS transactions found',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the SMS button to scan for new transactions',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionList() {
    return ListView.builder(
      itemCount: _parsedTransactions.length,
      itemBuilder: (context, index) {
        final transaction = _parsedTransactions[index];
        return _buildTransactionCard(transaction);
      },
    );
  }

  Widget _buildTransactionCard(ParsedTransaction transaction) {
    final isSelected = _selectedTransactions.contains(transaction.smsId);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: () => _toggleSelection(transaction.smsId),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: isSelected,
                    onChanged: (_) => _toggleSelection(transaction.smsId),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.merchant ?? 'Unknown Merchant',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatAmount(transaction),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: _getAmountColor(transaction),
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ),
                  ),
                  _buildConfidenceBadge(transaction.confidence),
                ],
              ),
              const SizedBox(height: 12),
              _buildTransactionDetails(transaction),
              if (transaction.needsManualReview) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Text(
                    'Needs Review',
                    style: TextStyle(
                      color: Colors.orange,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              ExpansionTile(
                title: const Text('SMS Details'),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'From: ${transaction.sender}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(transaction.originalMessage),
                      ],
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

  Widget _buildConfidenceBadge(double confidence) {
    Color color;
    String text;

    if (confidence >= 0.8) {
      color = Colors.green;
      text = 'High';
    } else if (confidence >= 0.6) {
      color = Colors.orange;
      text = 'Medium';
    } else {
      color = Colors.red;
      text = 'Low';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTransactionDetails(ParsedTransaction transaction) {
    final details = <Widget>[];

    details.add(_buildDetailRow('Bank', _getBankName(transaction.bankType)));
    details.add(
      _buildDetailRow(
        'Type',
        _getTransactionTypeName(transaction.transactionType),
      ),
    );

    if (transaction.accountNumber != null) {
      details.add(
        _buildDetailRow('Account', '***${transaction.accountNumber}'),
      );
    }

    if (transaction.referenceNumber != null) {
      details.add(_buildDetailRow('Reference', transaction.referenceNumber!));
    }

    details.add(
      _buildDetailRow(
        'Date',
        DateFormat(
          'MMM dd, yyyy HH:mm',
        ).format(transaction.transactionDate ?? transaction.smsTimestamp),
      ),
    );

    return Column(children: details);
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatAmount(ParsedTransaction transaction) {
    final amount = transaction.amount ?? 0.0;
    final currency = transaction.currency ?? 'INR';
    final prefix = transaction.transactionType.toString().contains('credit')
        ? '+'
        : '-';
    return '$prefix$currency ${amount.toStringAsFixed(2)}';
  }

  Color _getAmountColor(ParsedTransaction transaction) {
    return transaction.transactionType.toString().contains('credit')
        ? Colors.green
        : Colors.red;
  }

  String _getBankName(dynamic bankType) {
    return bankType.toString().split('.').last.toUpperCase();
  }

  String _getTransactionTypeName(dynamic transactionType) {
    return transactionType.toString().split('.').last.toUpperCase();
  }

  void _toggleSelection(String smsId) {
    setState(() {
      if (_selectedTransactions.contains(smsId)) {
        _selectedTransactions.remove(smsId);
      } else {
        _selectedTransactions.add(smsId);
      }
    });
  }

  void _selectAll() {
    setState(() {
      _selectedTransactions = _parsedTransactions.map((t) => t.smsId).toSet();
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedTransactions.clear();
    });
  }

  Future<void> _addSelectedTransactions() async {
    if (_selectedTransactions.isEmpty) return;

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Adding transactions...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final transactionProvider = Provider.of<TransactionProvider>(
        context,
        listen: false,
      );
      final accountProvider = Provider.of<AccountProvider>(
        context,
        listen: false,
      );

      // Ensure accounts are loaded
      if (accountProvider.accounts.isEmpty) {
        await accountProvider.loadAccounts();
      }

      // Get default account (first available account)
      if (accountProvider.accounts.isEmpty) {
        Navigator.of(context).pop(); // Close loading dialog
        _showError('No accounts available. Please create an account first.');
        return;
      }

      final defaultAccount = accountProvider.accounts.first;
      int addedCount = 0;
      int failedCount = 0;

      // Get selected transactions
      final selectedTransactionList = _parsedTransactions
          .where((t) => _selectedTransactions.contains(t.smsId))
          .toList();

      // Add each selected transaction
      for (final parsedTransaction in selectedTransactionList) {
        try {
          await transactionProvider.addTransaction(
            accountId: defaultAccount.id,
            description: _generateDescription(parsedTransaction),
            amount: parsedTransaction.amount ?? 0.0,
            category: _categorizeTransaction(parsedTransaction),
            forWhom: null,
            isDebit: _isDebitTransaction(parsedTransaction),
            notes: _generateNotes(parsedTransaction),
            timestamp:
                parsedTransaction.transactionDate ??
                parsedTransaction.smsTimestamp,
          );
          addedCount++;
        } catch (e) {
          failedCount++;
          print('Failed to add transaction: $e');
        }
      }

      // Close loading dialog
      Navigator.of(context).pop();

      if (addedCount > 0) {
        _showSuccess(
          '$addedCount transactions added successfully' +
              (failedCount > 0 ? ' ($failedCount failed)' : ''),
        );

        // Remove successfully added transactions from the list
        setState(() {
          _parsedTransactions.removeWhere(
            (t) => _selectedTransactions.contains(t.smsId),
          );
          _selectedTransactions.clear();
        });
      } else {
        _showError('Failed to add transactions');
      }
    } catch (e) {
      // Close loading dialog
      Navigator.of(context).pop();
      _showError('Failed to add transactions: $e');
    }
  }

  String _generateDescription(ParsedTransaction parsed) {
    if (parsed.merchant != null && parsed.merchant!.isNotEmpty) {
      return parsed.merchant!;
    }

    switch (parsed.transactionType) {
      case TransactionType.upi:
        return 'UPI Transaction';
      case TransactionType.atm:
        return 'ATM Withdrawal';
      case TransactionType.transfer:
        return 'Bank Transfer';
      default:
        return parsed.transactionType.toString().contains('credit')
            ? 'Received'
            : 'Payment';
    }
  }

  String _categorizeTransaction(ParsedTransaction parsed) {
    if (parsed.merchant != null) {
      final merchant = parsed.merchant!.toLowerCase();

      // Food and dining
      if (merchant.contains('restaurant') ||
          merchant.contains('food') ||
          merchant.contains('cafe') ||
          merchant.contains('hotel')) {
        return 'Food & Dining';
      }

      // Shopping
      if (merchant.contains('store') ||
          merchant.contains('shop') ||
          merchant.contains('mall') ||
          merchant.contains('amazon') ||
          merchant.contains('flipkart')) {
        return 'Shopping';
      }

      // Transportation
      if (merchant.contains('uber') ||
          merchant.contains('ola') ||
          merchant.contains('metro') ||
          merchant.contains('taxi')) {
        return 'Transportation';
      }

      // Fuel
      if (merchant.contains('petrol') ||
          merchant.contains('fuel') ||
          merchant.contains('gas') ||
          merchant.contains('hp') ||
          merchant.contains('ioc') ||
          merchant.contains('bpcl')) {
        return 'Fuel';
      }
    }

    // Default categories based on transaction type
    switch (parsed.transactionType) {
      case TransactionType.atm:
        return 'Cash';
      case TransactionType.credit:
        return 'Income';
      default:
        return 'Others';
    }
  }

  bool _isDebitTransaction(ParsedTransaction parsed) {
    switch (parsed.transactionType) {
      case TransactionType.credit:
        return false; // Credit is income
      case TransactionType.debit:
      case TransactionType.upi:
      case TransactionType.atm:
      case TransactionType.transfer:
        return true; // These are expenses
      default:
        return true; // Default to expense
    }
  }

  String _generateNotes(ParsedTransaction parsed) {
    final notes = <String>[];

    notes.add('Imported from SMS');
    notes.add('Sender: ${parsed.sender}');

    if (parsed.referenceNumber != null) {
      notes.add('Ref: ${parsed.referenceNumber}');
    }

    if (parsed.accountNumber != null) {
      notes.add('Account: ***${parsed.accountNumber}');
    }

    if (parsed.confidence < 1.0) {
      notes.add('Confidence: ${(parsed.confidence * 100).toStringAsFixed(0)}%');
    }

    return notes.join('\n');
  }
}
