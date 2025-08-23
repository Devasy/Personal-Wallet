import 'dart:io';
import 'package:csv/csv.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../models/account.dart';

class CSVImportService {
  static const Uuid _uuid = Uuid();

  static const List<String> supportedFormats = [
    'Personal Wallet Format',
    'Generic CSV Format',
  ];

  /// Import transactions from CSV file
  static Future<List<Transaction>> importTransactionsFromCSV(
    File csvFile,
    String format,
    List<Account> availableAccounts,
  ) async {
    final content = await csvFile.readAsString();
    return importTransactionsFromCSVText(content, format, availableAccounts);
  }

  /// Import transactions from CSV text content
  static Future<List<Transaction>> importTransactionsFromCSVText(
    String csvContent,
    String format,
    List<Account> availableAccounts,
  ) async {
    // Normalize line endings across platforms and rare unicode separators to ensure proper row splitting
    var normalizedContent = csvContent
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    // Replace Unicode Next Line (NEL), Line Separator, Paragraph Separator, VT, FF with \n
    normalizedContent = normalizedContent.replaceAll(
      RegExp('[\u000B\u000C\u0085\u2028\u2029]'),
      '\n',
    );

    // Parse CSV content with explicit EOL. We'll normalize cell values ourselves.
    final List<List<dynamic>> csvData = const CsvToListConverter(
      eol: '\n',
    ).convert(normalizedContent);

    if (csvData.isEmpty) {
      throw Exception('CSV content is empty');
    }

    switch (format) {
      case 'Personal Wallet Format':
        return _parsePersonalWalletFormat(csvData, availableAccounts);
      case 'Generic CSV Format':
        return _parseGenericFormat(csvData, availableAccounts);
      default:
        throw Exception('Unsupported CSV format: $format');
    }
  }

  /// Extract account balances from Personal Wallet CSV format
  static Map<String, double> extractAccountBalancesFromCSV(String csvContent) {
    final Map<String, double> accountBalances = {};

    // Normalize line endings
    var normalizedContent = csvContent
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    normalizedContent = normalizedContent.replaceAll(
      RegExp('[\u000B\u000C\u0085\u2028\u2029]'),
      '\n',
    );

    // Parse CSV content
    final List<List<dynamic>> csvData = const CsvToListConverter(
      eol: '\n',
    ).convert(normalizedContent);

    if (csvData.isEmpty) return accountBalances;

    // Get headers
    final headers = csvData[0].map((e) {
      String header = e.toString();
      header = header.replaceAll('\ufeff', '').trim().toLowerCase();
      header = header.replaceAll(RegExp(r"\s+"), '_');
      return header;
    }).toList();

    // Find account header
    String? accountHeaderKey;
    for (final candidate in const [
      'account',
      'account_name',
      'acct',
      'accountnumber',
      'account_no',
      'acc_name',
    ]) {
      if (headers.contains(candidate)) {
        accountHeaderKey = candidate;
        break;
      }
    }
    accountHeaderKey ??= 'account';

    // Check if balance column exists
    if (!headers.contains('balance')) {
      return accountBalances;
    }

    // Helper to safely get a cell by header key
    String _cell(List<dynamic> row, String key) {
      final idx = headers.indexOf(key);
      if (idx < 0 || idx >= row.length) return '';
      final val = row[idx];
      return val == null ? '' : val.toString().replaceAll('\ufeff', '').trim();
    }

    // Extract the latest balance for each account
    final Map<String, Map<String, dynamic>> latestByAccount = {};

    for (int i = 1; i < csvData.length; i++) {
      final row = csvData[i];
      if (row.isEmpty || row.length < 6) continue;

      final accountName = _cell(row, accountHeaderKey);
      final balanceStr = _cell(row, 'balance');
      final dateStr = _cell(row, 'date');

      if (accountName.isEmpty || balanceStr.isEmpty) continue;

      // Parse date
      DateTime? transactionDate;
      try {
        transactionDate = DateTime.parse(dateStr);
      } catch (_) {
        // Try common alternatives: dd-MM-yyyy, dd/MM/yyyy, yyyy/MM/dd
        final m1 = RegExp(
          r'^(\d{2})[-/](\d{2})[-/](\d{4})$',
        ).firstMatch(dateStr);
        if (m1 != null) {
          final d = int.parse(m1.group(1)!);
          final m = int.parse(m1.group(2)!);
          final y = int.parse(m1.group(3)!);
          transactionDate = DateTime(y, m, d);
        }
      }

      if (transactionDate == null) continue;

      // Parse balance
      double balance;
      try {
        final cleanBalance = balanceStr
            .replaceAll(RegExp(r'[^0-9\.-]'), '')
            .replaceAll(',', '');
        balance = double.parse(cleanBalance);
      } catch (_) {
        continue;
      }

      // Keep track of the latest transaction for each account
      final existing = latestByAccount[accountName.toLowerCase().trim()];
      if (existing == null || (transactionDate.isAfter(existing['date']))) {
        latestByAccount[accountName.toLowerCase().trim()] = {
          'balance': balance,
          'date': transactionDate,
          'accountName': accountName,
        };
      }
    }

    // Extract final balances
    for (final entry in latestByAccount.values) {
      accountBalances[entry['accountName']] = entry['balance'];
    }

    return accountBalances;
  }

  /// Parse Personal Wallet CSV format
  static List<Transaction> _parsePersonalWalletFormat(
    List<List<dynamic>> csvData,
    List<Account> availableAccounts,
  ) {
    final List<Transaction> transactions = [];
    final List<String> skippedRows = [];

    // Expected headers: Date,Account,Type,Amount,Description,Category,For_Whom,Balance,Is_Closed,Group_ID,UPI_Type,UPI_Recipient
    final headers = csvData[0].map((e) {
      String header = e.toString();
      // Normalize header names: trim, remove BOM, lowercase, collapse spaces to underscore
      header = header.replaceAll('\ufeff', '').trim().toLowerCase();
      header = header.replaceAll(RegExp(r"\s+"), '_');
      return header;
    }).toList();

    print('Headers found: $headers'); // Debug print
    print('Number of headers: ${headers.length}'); // Debug print
    print('Total CSV rows: ${csvData.length}'); // Debug print

    // Validate headers - more flexible matching
    final requiredHeaders = [
      'date',
      // be tolerant to different account header names
      // we'll verify presence later with a check across variants
      'type',
      'amount',
      'description',
      'category',
    ];
    for (final header in requiredHeaders) {
      if (!headers.contains(header)) {
        throw Exception(
          'Missing required header: $header. Found headers: $headers',
        );
      }
    }

    // Determine which header represents account
    String? accountHeaderKey;
    for (final candidate in const [
      'account',
      'account_name',
      'acct',
      'accountnumber',
      'account_no',
      'acc_name',
    ]) {
      if (headers.contains(candidate)) {
        accountHeaderKey = candidate;
        break;
      }
    }
    accountHeaderKey ??= 'account'; // default to 'account' if none matched

    // Helper to safely get a cell by header key
    String _cell(List<dynamic> row, String key) {
      final idx = headers.indexOf(key);
      if (idx < 0 || idx >= row.length) return '';
      final val = row[idx];
      return val == null ? '' : val.toString().replaceAll('\ufeff', '').trim();
    }

    // Flexible date parse
    DateTime? _parseDate(String s) {
      final value = s.trim();
      if (value.isEmpty) return null;
      try {
        return DateTime.parse(value);
      } catch (_) {
        // Try common alternatives: dd-MM-yyyy, dd/MM/yyyy, yyyy/MM/dd
        final m1 = RegExp(r'^(\d{2})[-/](\d{2})[-/](\d{4})$').firstMatch(value);
        if (m1 != null) {
          final d = int.parse(m1.group(1)!);
          final m = int.parse(m1.group(2)!);
          final y = int.parse(m1.group(3)!);
          return DateTime(y, m, d);
        }
        final m2 = RegExp(r'^(\d{4})[/](\d{2})[/](\d{2})$').firstMatch(value);
        if (m2 != null) {
          final y = int.parse(m2.group(1)!);
          final m = int.parse(m2.group(2)!);
          final d = int.parse(m2.group(3)!);
          return DateTime(y, m, d);
        }
        return null;
      }
    }

    // Robust amount normalization
    String _normalizeAmount(String s) {
      // Keep digits, dot and minus only; remove currency symbols, spaces, commas, etc.
      final cleaned = s.replaceAll(RegExp(r'[^0-9\.-]'), '');
      // Also handle numbers like '1,234.56' which may still contain stray commas
      return cleaned.replaceAll(',', '').trim();
    }

    for (int i = 1; i < csvData.length; i++) {
      try {
        final row = csvData[i];
        // Skip empty or whitespace-only rows
        if (row.isEmpty ||
            row.every((c) => (c?.toString().trim().isEmpty ?? true))) {
          continue;
        }
        print('Processing row $i with ${row.length} columns'); // Debug print

        if (row.length < 6) {
          skippedRows.add('Row $i: Insufficient columns (${row.length})');
          print(
            'Skipping row $i: Insufficient columns (${row.length})',
          ); // Debug print
          continue; // Skip incomplete rows
        }

        final dateStr = _cell(row, 'date');
        final accountName = _cell(row, accountHeaderKey);
        final type = _cell(row, 'type').toLowerCase();
        final amountStrRaw = _cell(row, 'amount');
        final description = _cell(row, 'description');
        final category = _cell(row, 'category');

        print(
          'Parsed values - Date: $dateStr, Account: $accountName, Type: $type, Amount: $amountStrRaw',
        ); // Debug print

        // More flexible for_whom matching
        String? forWhom;
        if (headers.contains('for_whom')) {
          forWhom = _cell(row, 'for_whom');
        } else if (headers.contains('for whom')) {
          forWhom = _cell(row, 'for whom');
        } else if (headers.contains('forwhom')) {
          forWhom = _cell(row, 'forwhom');
        }

        // Parse date with more flexibility
        final transactionDate = _parseDate(dateStr);

        if (transactionDate == null) {
          skippedRows.add('Row $i: Could not parse date: $dateStr');
          continue;
        }

        // Parse amount
        double amount;
        try {
          final amtStr = _normalizeAmount(amountStrRaw);
          amount = double.parse(amtStr);
          print('Parsed amount successfully: $amount'); // Debug print
        } catch (e) {
          skippedRows.add('Row $i: Invalid amount: $amountStrRaw');
          print(
            'Skipping row $i: Invalid amount: $amountStrRaw, Error: $e',
          ); // Debug print
          continue; // Skip rows with invalid amounts
        }

        // Find or create account
        Account? account = availableAccounts.firstWhere(
          (acc) =>
              acc.name.toLowerCase().trim() == accountName.toLowerCase().trim(),
          orElse: () => Account(
            id: _uuid.v4(),
            name: accountName.isEmpty ? 'Imported Account' : accountName,
            type: AccountType.checking,
            currencyCode: 'INR',
            color: 0xFF2196F3, // Blue color
            balance: 0,
            isActive: true,
            createdAt: DateTime.now(),
          ),
        );

        // If account doesn't exist in the list, add it
        if (!availableAccounts.any(
          (acc) =>
              acc.name.toLowerCase().trim() ==
              account.name.toLowerCase().trim(),
        )) {
          availableAccounts.add(account);
        }

        // Create transaction
        final transaction = Transaction(
          id: _uuid.v4(),
          accountId: account.id,
          amount: amount,
          originalCurrency: 'INR',
          convertedAmount: amount, // Assuming same currency
          description: description,
          category: _mapCategory(category),
          isDebit: type == 'debit',
          timestamp: transactionDate,
          forWhom: forWhom?.isNotEmpty == true ? forWhom : null,
          notes: null,
        );

        print(
          'Created transaction: ID=${transaction.id}, Account=${account.name}, Amount=$amount, Type=$type, Date=$transactionDate',
        ); // Debug print

        transactions.add(transaction);
        print(
          'Transactions list now has ${transactions.length} items',
        ); // Debug print
      } catch (e) {
        // Skip invalid rows and continue
        print('Error processing row $i: $e'); // Debug print
        skippedRows.add('Row $i: Error processing - $e');
        continue;
      }
    }

    // Debug information
    print(
      'Processed ${csvData.length - 1} rows, created ${transactions.length} transactions',
    );
    if (skippedRows.isNotEmpty) {
      print('Skipped rows: $skippedRows');
    }

    return transactions;
  }

  /// Parse generic CSV format
  static List<Transaction> _parseGenericFormat(
    List<List<dynamic>> csvData,
    List<Account> availableAccounts,
  ) {
    final List<Transaction> transactions = [];

    // Expected headers: Date,Amount,Description,Category,Type
    final headers = csvData[0].map((e) => e.toString().toLowerCase()).toList();

    // Validate headers
    final requiredHeaders = ['date', 'amount', 'description'];
    for (final header in requiredHeaders) {
      if (!headers.contains(header)) {
        throw Exception('Missing required header: $header');
      }
    }

    // Use first available account or create a default one
    Account defaultAccount;
    if (availableAccounts.isNotEmpty) {
      defaultAccount = availableAccounts.first;
    } else {
      defaultAccount = Account(
        id: _uuid.v4(),
        name: 'Imported Account',
        type: AccountType.checking,
        currencyCode: 'INR',
        color: 0xFF4CAF50, // Green color
        balance: 0,
        isActive: true,
        createdAt: DateTime.now(),
      );
      availableAccounts.add(defaultAccount);
    }

    for (int i = 1; i < csvData.length; i++) {
      try {
        final row = csvData[i];
        if (row.length < headers.length) continue;

        final dateStr = row[headers.indexOf('date')]?.toString() ?? '';
        final amountStr = row[headers.indexOf('amount')]?.toString() ?? '0';
        final description =
            row[headers.indexOf('description')]?.toString() ?? '';
        final category = headers.contains('category')
            ? row[headers.indexOf('category')]?.toString() ?? 'Other'
            : 'Other';
        final type = headers.contains('type')
            ? row[headers.indexOf('type')]?.toString().toLowerCase()
            : null;

        // Parse date
        DateTime? transactionDate;
        try {
          transactionDate = DateTime.parse(dateStr);
        } catch (e) {
          continue;
        }

        // Parse amount
        double amount;
        try {
          amount = double.parse(amountStr.replaceAll(',', ''));
        } catch (e) {
          continue;
        }

        // Determine if it's debit or credit
        bool isDebit = true;
        if (type != null) {
          isDebit =
              type.contains('debit') ||
              type.contains('expense') ||
              type.contains('out');
        } else {
          // If no type specified, assume negative amounts are debits
          isDebit = amount < 0;
          amount = amount.abs();
        }

        final transaction = Transaction(
          id: _uuid.v4(),
          accountId: defaultAccount.id,
          amount: amount,
          originalCurrency: 'INR',
          convertedAmount: amount,
          description: description,
          category: _mapCategory(category),
          isDebit: isDebit,
          timestamp: transactionDate,
          forWhom: null,
          notes: null,
        );

        transactions.add(transaction);
      } catch (e) {
        continue;
      }
    }

    return transactions;
  }

  /// Map category names to standardized categories
  static String _mapCategory(String category) {
    final categoryLower = category.toLowerCase();

    // Map common category variations
    const categoryMap = {
      'food': 'Food',
      'meals': 'Food',
      'restaurant': 'Food',
      'groceries': 'Food',

      'transport': 'Transportation',
      'travel': 'Transportation',
      'fuel': 'Transportation',
      'vehicle/asset': 'Transportation',

      'entertainment': 'Entertainment',
      'movies': 'Entertainment',
      'games': 'Entertainment',

      'bills': 'Bills',
      'utilities': 'Bills',
      'electricity': 'Bills',
      'water': 'Bills',

      'shopping': 'Shopping',
      'clothes': 'Shopping',
      'personal': 'Personal',

      'health': 'Healthcare',
      'medical': 'Healthcare',
      'doctor': 'Healthcare',

      'income': 'Income',
      'salary': 'Income',
      'wages': 'Income',

      'transfer': 'Transfer',
      'gift': 'Gift',
      'family': 'Family',
    };

    for (final key in categoryMap.keys) {
      if (categoryLower.contains(key)) {
        return categoryMap[key]!;
      }
    }

    // If no mapping found, capitalize first letter
    return category.isNotEmpty
        ? category[0].toUpperCase() + category.substring(1).toLowerCase()
        : 'Other';
  }

  /// Get sample CSV format for user reference
  static String getSampleCSVFormat(String format) {
    switch (format) {
      case 'Personal Wallet Format':
        return '''Date,Account,Type,Amount,Description,Category,For_Whom
2024-04-05,Axis,debit,1,UPI Payment to Friend,Personal,Friends
2024-04-06,Axis,credit,257.64,Salary Payment,Income,Self
2024-04-06,Axis,debit,150,Restaurant Bill,Food,Friends
2024-04-07,RBL,credit,8903,Freelance Payment,Income,Self
2024-04-10,Axis,debit,501.9,Electricity Bill,Bills,Family''';

      case 'Generic CSV Format':
        return '''Date,Amount,Description,Category,Type
2024-04-05,1.00,UPI Payment to Friend,Personal,debit
2024-04-06,257.64,Salary Payment,Income,credit
2024-04-06,150.00,Restaurant Bill,Food,debit
2024-04-07,8903.00,Freelance Payment,Income,credit
2024-04-10,501.90,Electricity Bill,Bills,debit''';

      default:
        return '';
    }
  }
}
