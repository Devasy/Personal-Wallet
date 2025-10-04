import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/csv_import_service.dart';
import '../core/providers/transaction_provider.dart';
import '../core/providers/account_provider.dart';
import '../services/database_service.dart';
import '../models/account.dart';
import '../models/transaction.dart';
import '../utils/logger.dart';

class CSVImportWidget extends ConsumerStatefulWidget {
  const CSVImportWidget({super.key});

  @override
  ConsumerState<CSVImportWidget> createState() => _CSVImportWidgetState();
}

class _CSVImportWidgetState extends ConsumerState<CSVImportWidget> {
  String? _selectedFilePath;
  String _selectedFormat = 'Personal Wallet Format';
  bool _isImporting = false;
  List<Transaction>? _previewTransactions;
  // holds accounts discovered/created during parsing so we can persist with stable IDs
  List<Account> _parsedAccounts = [];
  String? _errorMessage;
  bool _useTextInput = false;
  final TextEditingController _csvTextController = TextEditingController();

  @override
  void dispose() {
    _csvTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import CSV Data'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Import your transaction data from a CSV file. Select the format that matches your CSV structure.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),

              // Format Selection
              const Text(
                'CSV Format:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _selectedFormat,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                items: CSVImportService.supportedFormats.map((format) {
                  return DropdownMenuItem(value: format, child: Text(format));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedFormat = value!;
                    _previewTransactions = null;
                    _errorMessage = null;
                  });
                },
              ),
              const SizedBox(height: 16),

              // Sample Format Display
              _buildSampleFormat(),
              const SizedBox(height: 16),

              // Input Method Selection
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _useTextInput = false;
                          _selectedFilePath = null;
                          _csvTextController.clear();
                          _previewTransactions = null;
                          _errorMessage = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _useTextInput == false
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outline,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          color: _useTextInput == false
                              ? Theme.of(context).colorScheme.primaryContainer
                                    .withValues(alpha: 0.1)
                              : Colors.transparent,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _useTextInput == false
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: _useTextInput == false
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(child: Text('Upload File')),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _useTextInput = true;
                          _selectedFilePath = null;
                          _csvTextController.clear();
                          _previewTransactions = null;
                          _errorMessage = null;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _useTextInput == true
                                ? Theme.of(context).colorScheme.primary
                                : Theme.of(context).colorScheme.outline,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(8),
                          color: _useTextInput == true
                              ? Theme.of(context).colorScheme.primaryContainer
                                    .withValues(alpha: 0.1)
                              : Colors.transparent,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _useTextInput == true
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              color: _useTextInput == true
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(child: Text('Paste Content')),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // File Selection or Text Input
              if (!_useTextInput) ...[
                const Text(
                  'Select CSV File:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _selectedFilePath != null
                              ? _selectedFilePath!
                                    .split(Platform.pathSeparator)
                                    .last
                              : 'No file selected',
                          style: TextStyle(
                            color: _selectedFilePath != null
                                ? Colors.black
                                : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _selectFile,
                      icon: const Icon(Icons.file_open),
                      label: const Text('Browse'),
                    ),
                  ],
                ),
              ] else ...[
                const Text(
                  'Paste CSV Content:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _csvTextController,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText:
                        'Paste your CSV content here...\n\nExample:\nDate,Account,Type,Amount,Description,Category\n2024-01-01,Savings,debit,100.00,Coffee Shop,Food',
                    contentPadding: EdgeInsets.all(12),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _previewTransactions = null;
                      _errorMessage = null;
                    });
                  },
                ),
              ],
              const SizedBox(height: 16),

              // Preview or Error
              if (_errorMessage != null) _buildErrorMessage(),
              if (_previewTransactions != null) _buildPreview(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (((_selectedFilePath != null && !_useTextInput) ||
                (_csvTextController.text.isNotEmpty && _useTextInput)) &&
            !_isImporting)
          ElevatedButton.icon(
            onPressed: _previewTransactions == null
                ? _previewImport
                : _importTransactions,
            icon: Icon(
              _previewTransactions == null ? Icons.preview : Icons.upload,
            ),
            label: Text(_previewTransactions == null ? 'Preview' : 'Import'),
          ),
        if (_isImporting)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: CircularProgressIndicator(),
          ),
      ],
    );
  }

  Widget _buildSampleFormat() {
    final sampleText = CSVImportService.getSampleCSVFormat(_selectedFormat);

    return ExpansionTile(
      title: const Text('Sample Format'),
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sample CSV Data:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  if (_useTextInput)
                    TextButton.icon(
                      onPressed: () {
                        _csvTextController.text = sampleText;
                        setState(() {
                          _previewTransactions = null;
                          _errorMessage = null;
                        });
                      },
                      icon: const Icon(Icons.content_copy, size: 16),
                      label: const Text(
                        'Copy to Input',
                        style: TextStyle(fontSize: 12),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                sampleText,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        border: Border.all(color: Colors.red),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          const Icon(Icons.error, color: Colors.red),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    final previewCount = _previewTransactions!.length > 5
        ? 5
        : _previewTransactions!.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Preview (${_previewTransactions!.length} transactions found)',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        'Description',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Amount',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Category',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Date',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              // Preview rows
              ...List.generate(previewCount, (index) {
                final transaction = _previewTransactions![index];
                return Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border(
                      top: index == 0
                          ? BorderSide.none
                          : const BorderSide(color: Colors.grey),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          transaction.description,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${transaction.isDebit ? '-' : '+'}\$${transaction.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: transaction.isDebit
                                ? Colors.red
                                : Colors.green,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          transaction.category,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${transaction.timestamp.month}/${transaction.timestamp.day}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (_previewTransactions!.length > 5)
                Container(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    '... and ${_previewTransactions!.length - 5} more transactions',
                    style: const TextStyle(
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _selectFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _selectedFilePath = result.files.first.path;
          _previewTransactions = null;
          _errorMessage = null;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error selecting file: $e';
      });
    }
  }

  Future<void> _previewImport() async {
    if (!_useTextInput && _selectedFilePath == null) return;
    if (_useTextInput && _csvTextController.text.isEmpty) return;

    setState(() {
      _isImporting = true;
      _errorMessage = null;
    });

    try {
      // Get accounts from Riverpod
      final accountsAsync = await ref.read(accountNotifierProvider.future);
      final availableAccounts = accountsAsync.toList();

      List<Transaction> transactions;

      if (_useTextInput) {
        // Parse from text input
        transactions = await CSVImportService.importTransactionsFromCSVText(
          _csvTextController.text,
          _selectedFormat,
          availableAccounts,
        );
      } else {
        // Parse from file
        final file = File(_selectedFilePath!);
        transactions = await CSVImportService.importTransactionsFromCSV(
          file,
          _selectedFormat,
          availableAccounts,
        );
      }

      setState(() {
        _previewTransactions = transactions;
        // capture the accounts list post-parse (it may have new accounts appended)
        _parsedAccounts = availableAccounts;
        _isImporting = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error parsing CSV: $e';
        _isImporting = false;
      });
    }
  }

  Future<void> _importTransactions() async {
    if (_previewTransactions == null) return;

    setState(() {
      _isImporting = true;
    });

    try {
      final transactionNotifier = ref.read(
        transactionNotifierProvider.notifier,
      );
      final accountNotifier = ref.read(accountNotifierProvider.notifier);

      // 1) Remove demo/sample data (default_account) if present
      final db = DatabaseService();
      await db.clearSampleDataIfPresent();

      // 2) Persist any accounts discovered during parsing that don't exist yet (by name)
      final currentAccounts = await ref.read(accountNotifierProvider.future);
      for (final account in _parsedAccounts) {
        final existsByName = currentAccounts.any(
          (a) =>
              a.name.toLowerCase().trim() == account.name.toLowerCase().trim(),
        );
        if (!existsByName) {
          await accountNotifier.addAccount(
            name: account.name,
            type: account.type,
            initialBalance: account.balance,
            currencyCode: account.currencyCode,
            color: account.color,
          );
        }
      }

      // Get updated accounts after additions
      final updatedAccounts = await ref.read(accountNotifierProvider.future);

      // Build a name->id map for final account IDs
      final Map<String, String> nameToId = {
        for (final a in updatedAccounts) a.name.toLowerCase().trim(): a.id,
      };

      // 3) Import transactions mapped to final account IDs by account name
      for (final transaction in _previewTransactions!) {
        // Find the parsed account name using the transaction's accountId
        final parsedAccount = _parsedAccounts.firstWhere(
          (a) => a.id == transaction.accountId,
          orElse: () =>
              // If not found (unlikely), fall back by first account
              (_parsedAccounts.isNotEmpty
              ? _parsedAccounts.first
              :
                // dummy account to keep analyzer happy; won't be used
                Account(
                  id: transaction.accountId,
                  name: '',
                  type: AccountType.checking,
                  balance: 0,
                  currencyCode: 'USD',
                  color: 0,
                  createdAt: DateTime.now(),
                )),
        );

        final finalAccountId =
            nameToId[parsedAccount.name.toLowerCase().trim()] ??
            // Fallback to original id if mapping missing
            transaction.accountId;

        await transactionNotifier.addTransaction(
          accountId: finalAccountId,
          description: transaction.description,
          amount: transaction.amount,
          category: transaction.category,
          forWhom: transaction.forWhom,
          isDebit: transaction.isDebit,
          notes: transaction.notes,
          timestamp: transaction.timestamp,
        );
      }

      // 4) Set account balances from CSV if Personal Wallet Format and we have CSV text
      if (_selectedFormat == 'Personal Wallet Format') {
        String csvContent = '';
        if (_useTextInput) {
          csvContent = _csvTextController.text;
        } else if (_selectedFilePath != null) {
          final file = File(_selectedFilePath!);
          csvContent = await file.readAsString();
        }

        if (csvContent.isNotEmpty) {
          final accountBalances =
              CSVImportService.extractAccountBalancesFromCSV(csvContent);

          for (final entry in accountBalances.entries) {
            final accountName = entry.key;
            final csvBalance = entry.value;

            try {
              await db.setAccountBalanceFromCSV(accountName, csvBalance);
              AppLogger.debug(
                'Set balance for $accountName to $csvBalance (calculated initial balance from difference)',
              );
            } catch (e) {
              AppLogger.debug('Error setting balance for $accountName: $e');
            }
          }
        }
      }

      // 4.5) Clean up any duplicate accounts created during import
      // Optional: await accountNotifier.removeDuplicateAccounts();

      // 5) Refresh providers so Home and Analytics reflect the latest
      ref.invalidate(accountNotifierProvider);
      ref.invalidate(transactionNotifierProvider);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Successfully imported ${_previewTransactions!.length} transactions',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error importing transactions: $e';
        _isImporting = false;
      });
    }
  }
}
