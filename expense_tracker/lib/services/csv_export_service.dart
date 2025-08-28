import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import '../models/transaction.dart';
import '../models/account.dart';
import '../services/database_service.dart';

class CSVExportService {
  static const String _filename = 'personal_wallet_export.csv';

  /// Export all transactions to CSV format
  static Future<String> exportTransactionsToCSV({
    List<Transaction>? transactions,
    List<Account>? accounts,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final DatabaseService dbService = DatabaseService();

    // Get data from database if not provided
    transactions ??= await dbService.getTransactions();
    accounts ??= await dbService.getAccounts();

    // Filter by date range if provided
    if (fromDate != null || toDate != null) {
      transactions = transactions.where((transaction) {
        final transactionDate = transaction.timestamp;
        final afterFromDate =
            fromDate == null ||
            transactionDate.isAfter(fromDate) ||
            transactionDate.isAtSameMomentAs(fromDate);
        final beforeToDate =
            toDate == null ||
            transactionDate.isBefore(toDate) ||
            transactionDate.isAtSameMomentAs(toDate);
        return afterFromDate && beforeToDate;
      }).toList();
    }

    // Create account name mapping
    final Map<String, String> accountIdToName = {
      for (final account in accounts) account.id: account.name,
    };

    // Create CSV data
    final List<List<dynamic>> csvData = [];

    // Headers matching the Personal Wallet Format
    csvData.add([
      'Date',
      'Account',
      'Type',
      'Amount',
      'Description',
      'Category',
      'For_Whom',
      'Balance',
      'Is_Closed',
      'Group_ID',
      'UPI_Type',
      'UPI_Recipient',
    ]);

    // Add transaction rows
    for (final transaction in transactions) {
      final accountName =
          accountIdToName[transaction.accountId] ?? 'Unknown Account';

      csvData.add([
        _formatDate(transaction.timestamp),
        accountName,
        transaction.isDebit ? 'Debit' : 'Credit',
        transaction.amount,
        transaction.description,
        transaction.category ?? 'Unknown',
        transaction.forWhom ?? '',
        '', // Balance - will be calculated separately if needed
        '', // Is_Closed - not implemented yet
        '', // Group_ID - not implemented yet
        '', // UPI_Type - not implemented yet
        '', // UPI_Recipient - not implemented yet
      ]);
    }

    // Add account balances at the end
    csvData.add([]); // Empty row separator
    csvData.add(['# Account Balances']);
    for (final account in accounts) {
      csvData.add([
        'BALANCE',
        account.name,
        '',
        account.balance,
        'Current Balance',
        '',
        '',
        account.balance,
        '',
        '',
        '',
        '',
      ]);
    }

    // Convert to CSV string
    final String csvString = const ListToCsvConverter().convert(csvData);

    return csvString;
  }

  /// Export transactions to CSV file in downloads folder
  static Future<File> exportTransactionsToFile({
    List<Transaction>? transactions,
    List<Account>? accounts,
    DateTime? fromDate,
    DateTime? toDate,
    String? customFilename,
  }) async {
    final csvString = await exportTransactionsToCSV(
      transactions: transactions,
      accounts: accounts,
      fromDate: fromDate,
      toDate: toDate,
    );

    // Get downloads directory
    Directory? downloadsDir;
    if (Platform.isAndroid) {
      downloadsDir = Directory('/storage/emulated/0/Download');
      if (!await downloadsDir.exists()) {
        downloadsDir = await getExternalStorageDirectory();
      }
    } else {
      downloadsDir = await getDownloadsDirectory();
    }

    // Fallback to app documents directory
    downloadsDir ??= await getApplicationDocumentsDirectory();

    // Create filename with timestamp
    final String timestamp = DateTime.now().toIso8601String().split('T')[0];
    final String filename =
        customFilename ?? '${_filename.split('.')[0]}_$timestamp.csv';

    // Write file
    final File file = File('${downloadsDir.path}/$filename');
    await file.writeAsString(csvString);

    return file;
  }

  /// Export account data only to CSV
  static Future<String> exportAccountsToCSV(List<Account> accounts) async {
    final List<List<dynamic>> csvData = [];

    // Headers
    csvData.add([
      'Account_Name',
      'Account_Type',
      'Current_Balance',
      'Initial_Balance',
      'Currency',
      'Status',
      'Created_Date',
      'Is_Debt',
    ]);

    // Add account rows
    for (final account in accounts) {
      csvData.add([
        account.name,
        account.type.name,
        account.balance,
        account.initialBalance,
        account.currencyCode,
        account.isActive ? 'Active' : 'Inactive',
        _formatDate(account.createdAt),
        account.isDebt ? 'Yes' : 'No',
      ]);
    }

    return const ListToCsvConverter().convert(csvData);
  }

  /// Get export statistics
  static Map<String, dynamic> getExportStats(
    List<Transaction> transactions,
    List<Account> accounts,
  ) {
    final Map<String, double> accountTotals = {};
    double totalIncome = 0;
    double totalExpense = 0;

    for (final transaction in transactions) {
      final accountName = accounts
          .firstWhere(
            (a) => a.id == transaction.accountId,
            orElse: () => Account(
              id: '',
              name: 'Unknown',
              type: AccountType.cash,
              balance: 0,
              currencyCode: 'USD',
              color: 0,
              createdAt: DateTime.now(),
            ),
          )
          .name;

      accountTotals[accountName] =
          (accountTotals[accountName] ?? 0) +
          (transaction.isDebit ? -transaction.amount : transaction.amount);

      if (transaction.isDebit) {
        totalExpense += transaction.amount;
      } else {
        totalIncome += transaction.amount;
      }
    }

    return {
      'totalTransactions': transactions.length,
      'totalIncome': totalIncome,
      'totalExpense': totalExpense,
      'netAmount': totalIncome - totalExpense,
      'accountCount': accounts.length,
      'accountTotals': accountTotals,
      'dateRange': transactions.isNotEmpty
          ? {
              'from': transactions
                  .map((t) => t.timestamp)
                  .reduce((a, b) => a.isBefore(b) ? a : b),
              'to': transactions
                  .map((t) => t.timestamp)
                  .reduce((a, b) => a.isAfter(b) ? a : b),
            }
          : null,
    };
  }

  static String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
