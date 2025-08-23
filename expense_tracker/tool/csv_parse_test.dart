import 'dart:io';

import 'package:expense_tracker/services/csv_import_service.dart';
import 'package:expense_tracker/models/account.dart';

Future<void> main(List<String> args) async {
  final filePath = args.isNotEmpty ? args.first : '../../labeled pw data.csv';

  final file = File(filePath);
  if (!await file.exists()) {
    stderr.writeln('File not found: ' + file.absolute.path);
    exit(1);
  }

  final content = await file.readAsString();
  final accounts = <Account>[];
  final txns = await CSVImportService.importTransactionsFromCSVText(
    content,
    'Personal Wallet Format',
    accounts,
  );

  print('Parsed transactions: ' + txns.length.toString());
  if (txns.isNotEmpty) {
    print(
      'First: ' +
          txns.first.description +
          ' | ' +
          txns.first.category +
          ' | ' +
          txns.first.amount.toString(),
    );
  }
}
