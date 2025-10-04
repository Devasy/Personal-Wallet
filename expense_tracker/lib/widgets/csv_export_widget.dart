import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../services/csv_export_service.dart';
import '../core/providers/transaction_provider.dart';
import '../core/providers/account_provider.dart';
import '../models/transaction.dart';

class CSVExportWidget extends ConsumerStatefulWidget {
  const CSVExportWidget({super.key});

  @override
  ConsumerState<CSVExportWidget> createState() => _CSVExportWidgetState();
}

class _CSVExportWidgetState extends ConsumerState<CSVExportWidget> {
  bool _isExporting = false;
  String _selectedExportType = 'All Data';
  DateTime? _fromDate;
  DateTime? _toDate;
  String? _customFilename;

  final TextEditingController _filenameController = TextEditingController();

  final List<String> _exportTypes = [
    'All Data',
    'Transactions Only',
    'Accounts Only',
    'Date Range',
  ];

  @override
  void dispose() {
    _filenameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Export Data to CSV'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.85,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Export your financial data to CSV format for backup or analysis in other applications.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),

              // Export Type Selection
              _buildExportTypeSelector(),
              const SizedBox(height: 16),

              // Date Range Selection (if date range is selected)
              if (_selectedExportType == 'Date Range') ...[
                _buildDateRangeSelector(),
                const SizedBox(height: 16),
              ],

              // Custom Filename
              _buildFilenameInput(),
              const SizedBox(height: 16),

              // Export Statistics Preview
              _buildExportPreview(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isExporting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isExporting ? null : _performExport,
          child: _isExporting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Export'),
        ),
      ],
    );
  }

  Widget _buildExportTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Export Type',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedExportType,
          isExpanded: true,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          ),
          items: _exportTypes.map((type) {
            return DropdownMenuItem(value: type, child: Text(type));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedExportType = value!;
              if (value != 'Date Range') {
                _fromDate = null;
                _toDate = null;
              }
            });
          },
        ),
      ],
    );
  }

  Widget _buildDateRangeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date Range',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(true),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _fromDate == null
                        ? 'From Date'
                        : DateFormat('MMM dd, yyyy').format(_fromDate!),
                    style: TextStyle(
                      color: _fromDate == null ? Colors.grey : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(false),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _toDate == null
                        ? 'To Date'
                        : DateFormat('MMM dd, yyyy').format(_toDate!),
                    style: TextStyle(
                      color: _toDate == null ? Colors.grey : null,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilenameInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Filename (optional)',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _filenameController,
          decoration: InputDecoration(
            hintText:
                'personal_wallet_export_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.csv',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            filled: true,
            fillColor: Theme.of(context).colorScheme.surfaceContainerLowest,
            suffixText: '.csv',
          ),
          onChanged: (value) {
            _customFilename = value.isNotEmpty ? '$value.csv' : null;
          },
        ),
      ],
    );
  }

  Widget _buildExportPreview() {
    return Consumer(
      builder: (context, ref, child) {
        final transactionsAsync = ref.watch(transactionNotifierProvider);
        final accountsAsync = ref.watch(accountNotifierProvider);

        return transactionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(child: Text('Error: $error')),
          data: (transactions) {
            return accountsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (accounts) {
                List<Transaction> filteredTransactions = transactions;

                // Apply filters based on selection
                if (_selectedExportType == 'Date Range' &&
                    (_fromDate != null || _toDate != null)) {
                  filteredTransactions = transactions.where((transaction) {
                    final transactionDate = transaction.timestamp;
                    final afterFromDate =
                        _fromDate == null ||
                        transactionDate.isAfter(_fromDate!) ||
                        transactionDate.isAtSameMomentAs(_fromDate!);
                    final beforeToDate =
                        _toDate == null ||
                        transactionDate.isBefore(_toDate!) ||
                        transactionDate.isAtSameMomentAs(_toDate!);
                    return afterFromDate && beforeToDate;
                  }).toList();
                }

                final stats = CSVExportService.getExportStats(
                  filteredTransactions,
                  accounts,
                );

                return Card(
                  color: Theme.of(context).colorScheme.surfaceContainerLowest,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Export Preview',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        _buildStatRow(
                          'Transactions:',
                          '${stats['totalTransactions']}',
                        ),
                        _buildStatRow('Accounts:', '${stats['accountCount']}'),
                        if (_selectedExportType != 'Accounts Only') ...[
                          _buildStatRow(
                            'Total Income:',
                            '\$${stats['totalIncome'].toStringAsFixed(2)}',
                          ),
                          _buildStatRow(
                            'Total Expense:',
                            '\$${stats['totalExpense'].toStringAsFixed(2)}',
                          ),
                          _buildStatRow(
                            'Net Amount:',
                            '\$${stats['netAmount'].toStringAsFixed(2)}',
                          ),
                        ],
                        if (stats['dateRange'] != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Date Range: ${DateFormat('MMM dd, yyyy').format(stats['dateRange']['from'])} - ${DateFormat('MMM dd, yyyy').format(stats['dateRange']['to'])}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDate(bool isFromDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isFromDate
          ? (_fromDate ?? DateTime.now())
          : (_toDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        if (isFromDate) {
          _fromDate = picked;
          // Ensure to date is not before from date
          if (_toDate != null && _toDate!.isBefore(picked)) {
            _toDate = picked;
          }
        } else {
          _toDate = picked;
          // Ensure from date is not after to date
          if (_fromDate != null && _fromDate!.isAfter(picked)) {
            _fromDate = picked;
          }
        }
      });
    }
  }

  Future<void> _performExport() async {
    setState(() => _isExporting = true);

    try {
      // Get data from Riverpod providers
      final transactions = await ref.read(transactionNotifierProvider.future);
      final accounts = await ref.read(accountNotifierProvider.future);

      File? exportedFile;

      switch (_selectedExportType) {
        case 'All Data':
          exportedFile = await CSVExportService.exportTransactionsToFile(
            transactions: transactions,
            accounts: accounts,
            customFilename: _customFilename,
          );
          break;

        case 'Transactions Only':
          exportedFile = await CSVExportService.exportTransactionsToFile(
            transactions: transactions,
            accounts: accounts,
            customFilename: _customFilename,
          );
          break;

        case 'Accounts Only':
          final csvString = await CSVExportService.exportAccountsToCSV(
            accounts,
          );
          // Create temp file for accounts only
          final filename =
              _customFilename ??
              'accounts_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.csv';
          exportedFile = File(
            '/tmp/$filename',
          ); // This will be improved to use proper path
          await exportedFile.writeAsString(csvString);
          break;

        case 'Date Range':
          exportedFile = await CSVExportService.exportTransactionsToFile(
            transactions: transactions,
            accounts: accounts,
            fromDate: _fromDate,
            toDate: _toDate,
            customFilename: _customFilename,
          );
          break;
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Data exported successfully to ${exportedFile?.path ?? 'Downloads'}',
            ),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'Open',
              onPressed: () {
                // TODO: Open file explorer or share file
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isExporting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
