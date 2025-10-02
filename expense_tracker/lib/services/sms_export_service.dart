import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:csv/csv.dart';
import '../models/parsed_transaction.dart';
import '../models/sms_message.dart';
import '../models/bank_sms_pattern.dart';
import '../utils/logger.dart';
import 'sms_service.dart';

class SmsExportService {
  final SmsService _smsService = SmsService();

  /// Export SMS data to CSV format
  Future<ExportResult> exportToCSV({
    int? daysBack,
    int? limit,
    String? fileName,
  }) async {
    try {
      // Get parsed transactions
      final data = await _getParsedData(daysBack: daysBack, limit: limit);

      if (data.isEmpty) {
        return ExportResult(
          success: false,
          message: 'No SMS transactions found to export',
        );
      }

      // Convert to CSV format
      final csvData = _convertToCSV(data);

      // Save to file
      final filePath = await _saveToFile(
        content: csvData,
        fileName:
            fileName ??
            'sms_transactions_${DateTime.now().millisecondsSinceEpoch}.csv',
        format: ExportFormat.csv,
      );

      return ExportResult(
        success: true,
        message: 'Exported ${data.length} transactions to CSV',
        filePath: filePath,
        recordCount: data.length,
      );
    } catch (e) {
      AppLogger.error('Failed to export to CSV: $e');
      return ExportResult(success: false, message: 'Failed to export: $e');
    }
  }

  /// Export SMS data to JSON format
  Future<ExportResult> exportToJSON({
    int? daysBack,
    int? limit,
    String? fileName,
  }) async {
    try {
      // Get parsed transactions
      final data = await _getParsedData(daysBack: daysBack, limit: limit);

      if (data.isEmpty) {
        return ExportResult(
          success: false,
          message: 'No SMS transactions found to export',
        );
      }

      // Convert to JSON format
      final jsonData = _convertToJSON(data);

      // Save to file
      final filePath = await _saveToFile(
        content: jsonData,
        fileName:
            fileName ??
            'sms_transactions_${DateTime.now().millisecondsSinceEpoch}.json',
        format: ExportFormat.json,
      );

      return ExportResult(
        success: true,
        message: 'Exported ${data.length} transactions to JSON',
        filePath: filePath,
        recordCount: data.length,
      );
    } catch (e) {
      AppLogger.error('Failed to export to JSON: $e');
      return ExportResult(success: false, message: 'Failed to export: $e');
    }
  }

  /// Export SMS data with LLM training structure
  Future<ExportResult> exportForLLMTraining({
    int? daysBack,
    int? limit,
    String? fileName,
  }) async {
    try {
      // Get parsed transactions
      final data = await _getParsedData(daysBack: daysBack, limit: limit);

      if (data.isEmpty) {
        return ExportResult(
          success: false,
          message: 'No SMS transactions found to export',
        );
      }

      // Convert to LLM training format
      final trainingData = _convertToLLMTrainingFormat(data);

      // Save to file
      final filePath = await _saveToFile(
        content: trainingData,
        fileName:
            fileName ??
            'sms_llm_training_${DateTime.now().millisecondsSinceEpoch}.json',
        format: ExportFormat.json,
      );

      return ExportResult(
        success: true,
        message: 'Exported ${data.length} transactions for LLM training',
        filePath: filePath,
        recordCount: data.length,
      );
    } catch (e) {
      AppLogger.error('Failed to export for LLM training: $e');
      return ExportResult(success: false, message: 'Failed to export: $e');
    }
  }

  /// Get parsed SMS data from service
  Future<List<SmsExportData>> _getParsedData({
    int? daysBack,
    int? limit,
  }) async {
    final exportData = <SmsExportData>[];

    // Get recent SMS messages
    final smsMessages = await _smsService.getRecentBankSms(
      daysBack: daysBack,
      limit: limit,
    );

    // Parse each message
    for (final sms in smsMessages) {
      final parsedTransactions = _smsService.parseMessages([sms]);

      if (parsedTransactions.isNotEmpty) {
        // Use first parsed transaction (should be only one per SMS)
        final parsed = parsedTransactions.first;

        exportData.add(
          SmsExportData(smsMessage: sms, parsedTransaction: parsed),
        );
      } else {
        // Include unparsed SMS for analysis
        exportData.add(SmsExportData(smsMessage: sms, parsedTransaction: null));
      }
    }

    return exportData;
  }

  /// Convert data to CSV format
  String _convertToCSV(List<SmsExportData> data) {
    final List<List<dynamic>> csvRows = [];

    // Header row
    csvRows.add([
      'SMS_ID',
      'SENDER',
      'SMS_BODY',
      'SMS_TIMESTAMP',
      'PARSED_AMOUNT',
      'PARSED_TRANSACTION_TYPE',
      'PARSED_ACCOUNT_NUMBER',
      'PARSED_MERCHANT',
      'PARSED_BANK_TYPE',
      'PARSED_CONFIDENCE',
      'PREDICTED_DEBIT_CREDIT',
      'PREDICTED_ACCOUNT_LAST4',
      'PREDICTED_CATEGORY',
      'REQUIRES_REVIEW',
      'REFERENCE_NUMBER',
      'UPI_ID',
      'BALANCE_AFTER',
    ]);

    // Data rows
    for (final item in data) {
      final sms = item.smsMessage;
      final parsed = item.parsedTransaction;

      csvRows.add([
        sms.id,
        sms.sender,
        sms.body
            .replaceAll('\n', ' ')
            .replaceAll('\r', ' '), // Clean line breaks
        sms.timestamp.toIso8601String(),
        parsed?.amount?.toString() ?? '',
        parsed?.transactionType.toString().split('.').last ?? '',
        parsed?.accountNumber ?? '',
        parsed?.merchant ?? '',
        parsed?.bankType.toString().split('.').last ?? '',
        parsed?.confidence.toString() ?? '',
        _predictDebitCredit(parsed),
        _extractAccountLast4(sms.body, parsed),
        _predictCategory(parsed),
        parsed?.requiresReview.toString() ?? 'true',
        parsed?.referenceNumber ?? '',
        parsed?.upiId ?? '',
        parsed?.balance?.toString() ?? '',
      ]);
    }

    return const ListToCsvConverter().convert(csvRows);
  }

  /// Convert data to JSON format
  String _convertToJSON(List<SmsExportData> data) {
    final jsonList = data.map((item) {
      final sms = item.smsMessage;
      final parsed = item.parsedTransaction;

      return {
        'sms_id': sms.id,
        'sender': sms.sender,
        'sms_body': sms.body,
        'sms_timestamp': sms.timestamp.toIso8601String(),
        'parsed_data': parsed != null
            ? {
                'amount': parsed.amount,
                'transaction_type': parsed.transactionType
                    .toString()
                    .split('.')
                    .last,
                'account_number': parsed.accountNumber,
                'merchant': parsed.merchant,
                'bank_type': parsed.bankType.toString().split('.').last,
                'confidence': parsed.confidence,
                'reference_number': parsed.referenceNumber,
                'upi_id': parsed.upiId,
                'balance_after': parsed.balance,
                'requires_review': parsed.requiresReview,
              }
            : null,
        'predictions': {
          'debit_credit': _predictDebitCredit(parsed),
          'account_last4': _extractAccountLast4(sms.body, parsed),
          'predicted_category': _predictCategory(parsed),
        },
      };
    }).toList();

    return jsonEncode(jsonList);
  }

  /// Convert data to LLM training format
  String _convertToLLMTrainingFormat(List<SmsExportData> data) {
    final trainingData = {
      'metadata': {
        'export_timestamp': DateTime.now().toIso8601String(),
        'total_records': data.length,
        'export_purpose': 'LLM_TRAINING',
        'fields': {
          'input': 'sms_body - The raw SMS text to be analyzed',
          'labels': {
            'debit_credit': 'DEBIT or CREDIT transaction type',
            'account_last4': 'Last 4 digits of account number (unmasked)',
            'category': 'Predicted transaction category',
          },
        },
      },
      'training_samples': data.map((item) {
        final sms = item.smsMessage;
        final parsed = item.parsedTransaction;

        return {
          'id': sms.id,
          'input': sms.body,
          'metadata': {
            'sender': sms.sender,
            'timestamp': sms.timestamp.toIso8601String(),
            'confidence': parsed?.confidence ?? 0.0,
          },
          'labels': {
            'debit_credit': _predictDebitCredit(parsed),
            'account_last4': _extractAccountLast4(sms.body, parsed),
            'category': _predictCategory(parsed),
          },
          'current_parsing': parsed != null
              ? {
                  'amount': parsed.amount,
                  'merchant': parsed.merchant,
                  'transaction_type': parsed.transactionType
                      .toString()
                      .split('.')
                      .last,
                  'bank_type': parsed.bankType.toString().split('.').last,
                }
              : null,
        };
      }).toList(),
    };

    return jsonEncode(trainingData);
  }

  /// Predict DEBIT/CREDIT from parsed transaction
  String _predictDebitCredit(ParsedTransaction? parsed) {
    if (parsed == null) return 'UNKNOWN';

    switch (parsed.transactionType) {
      case TransactionType.credit:
        return 'CREDIT';
      case TransactionType.debit:
      case TransactionType.upi:
      case TransactionType.atm:
      case TransactionType.transfer:
        return 'DEBIT';
      default:
        return 'UNKNOWN';
    }
  }

  /// Extract account last 4 digits
  String _extractAccountLast4(String smsBody, ParsedTransaction? parsed) {
    // First try from parsed data
    if (parsed?.accountNumber != null && parsed!.accountNumber!.length >= 4) {
      return parsed.accountNumber!.substring(parsed.accountNumber!.length - 4);
    }

    // Try to extract from SMS body using regex patterns
    final patterns = [
      RegExp(r'a/c\s+[Xx]*(\d{4})', caseSensitive: false),
      RegExp(r'account\s+[Xx]*(\d{4})', caseSensitive: false),
      RegExp(r'ending\s+(\d{4})', caseSensitive: false),
      RegExp(r'[Xx]{2,}(\d{4})', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(smsBody);
      if (match != null && match.group(1) != null) {
        return match.group(1)!;
      }
    }

    return 'UNKNOWN';
  }

  /// Predict transaction category
  String _predictCategory(ParsedTransaction? parsed) {
    if (parsed == null) return 'UNKNOWN';

    final merchant = parsed.merchant?.toLowerCase() ?? '';
    final body = parsed.originalMessage.toLowerCase();

    // Category prediction based on merchant and keywords
    if (merchant.contains('amazon') ||
        merchant.contains('flipkart') ||
        merchant.contains('myntra') ||
        body.contains('shopping')) {
      return 'SHOPPING';
    }

    if (merchant.contains('uber') ||
        merchant.contains('ola') ||
        merchant.contains('rapido') ||
        body.contains('taxi')) {
      return 'TRANSPORTATION';
    }

    if (merchant.contains('zomato') ||
        merchant.contains('swiggy') ||
        merchant.contains('food') ||
        body.contains('restaurant')) {
      return 'FOOD';
    }

    if (body.contains('salary') || body.contains('increment')) {
      return 'SALARY';
    }

    if (body.contains('atm') || parsed.transactionType == TransactionType.atm) {
      return 'CASH';
    }

    if (parsed.transactionType == TransactionType.credit) {
      return 'INCOME';
    }

    return 'OTHERS';
  }

  /// Save content to file in phone storage
  Future<String> _saveToFile({
    required String content,
    required String fileName,
    required ExportFormat format,
  }) async {
    // Get the downloads directory or documents directory (same approach as CSV export)
    Directory? directory;
    try {
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else {
        // For iOS, use documents directory
        directory = await getApplicationDocumentsDirectory();
      }
    } catch (e) {
      // Fallback to app documents directory
      directory = await getApplicationDocumentsDirectory();
    }

    // Fallback to app documents directory if still null
    directory ??= await getApplicationDocumentsDirectory();

    // Create a subdirectory for SMS exports
    if (directory.path.contains('Download')) {
      // If we're in Downloads, create SMS_Exports subfolder
      directory = Directory('${directory.path}/SMS_Exports');
    } else {
      // If we're in app directory, create SMS_Exports subfolder
      directory = Directory('${directory.path}/SMS_Exports');
    }
    
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final file = File('${directory.path}/$fileName');
    await file.writeAsString(content);

    AppLogger.info('SMS data exported to: ${file.path}');
    return file.path;
  }

  /// Get export directory path
  Future<String?> getExportDirectory() async {
    try {
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download');
        if (!await directory.exists()) {
          directory = await getExternalStorageDirectory();
        }
      } else {
        directory = await getApplicationDocumentsDirectory();
      }
      
      if (directory != null) {
        directory = Directory('${directory.path}/SMS_Exports');
        return directory.path;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// List previously exported files
  Future<List<ExportedFile>> getExportedFiles() async {
    try {
      final directory = await getExportDirectory();
      if (directory == null) return [];

      final dir = Directory(directory);
      if (!await dir.exists()) return [];

      final files = await dir.list().toList();
      final exportedFiles = <ExportedFile>[];

      for (final file in files) {
        if (file is File) {
          final stat = await file.stat();
          final name = file.path.split('/').last;

          exportedFiles.add(
            ExportedFile(
              name: name,
              path: file.path,
              size: stat.size,
              createdAt: stat.modified,
              format: name.endsWith('.csv')
                  ? ExportFormat.csv
                  : ExportFormat.json,
            ),
          );
        }
      }

      // Sort by creation date (newest first)
      exportedFiles.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return exportedFiles;
    } catch (e) {
      AppLogger.error('Failed to get exported files: $e');
      return [];
    }
  }

  /// Delete an exported file
  Future<bool> deleteExportedFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      AppLogger.error('Failed to delete file: $e');
      return false;
    }
  }
}

/// Data class for SMS export
class SmsExportData {
  final SmsMessage smsMessage;
  final ParsedTransaction? parsedTransaction;

  SmsExportData({required this.smsMessage, this.parsedTransaction});
}

/// Export result class
class ExportResult {
  final bool success;
  final String message;
  final String? filePath;
  final int? recordCount;

  ExportResult({
    required this.success,
    required this.message,
    this.filePath,
    this.recordCount,
  });
}

/// Export format enum
enum ExportFormat { csv, json }

/// Exported file info
class ExportedFile {
  final String name;
  final String path;
  final int size;
  final DateTime createdAt;
  final ExportFormat format;

  ExportedFile({
    required this.name,
    required this.path,
    required this.size,
    required this.createdAt,
    required this.format,
  });

  String get formattedSize {
    if (size < 1024) return '${size}B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)}KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}
