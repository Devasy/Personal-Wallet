import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import '../models/llm_models.dart';
import '../utils/logger.dart';

/// Utility class for processing exported CSV data for LLM training and analysis
class CSVProcessingUtility {
  /// Read and process CSV file exported by SMS Export Service
  Future<CSVProcessingResult> processExportedCSV(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return CSVProcessingResult(
          success: false,
          error: 'File not found: $filePath',
        );
      }

      final content = await file.readAsString();
      final csvData = const CsvToListConverter().convert(content);

      if (csvData.isEmpty) {
        return CSVProcessingResult(success: false, error: 'CSV file is empty');
      }

      // Parse CSV data
      final result = _parseCSVData(csvData);

      return CSVProcessingResult(
        success: true,
        data: result.data,
        metadata: result.metadata,
        processingStats: result.processingStats,
      );
    } catch (e) {
      AppLogger.error('Failed to process CSV: $e');
      return CSVProcessingResult(
        success: false,
        error: 'Processing failed: $e',
      );
    }
  }

  /// Parse CSV data into structured format
  _CSVParseResult _parseCSVData(List<List<dynamic>> csvData) {
    final headers = csvData.first.map((e) => e.toString()).toList();
    final dataRows = csvData.skip(1).toList();

    final processedData = <ProcessedSMSData>[];
    final stats = ProcessingStats();

    for (int i = 0; i < dataRows.length; i++) {
      try {
        final row = dataRows[i];
        final smsData = _parseCSVRow(headers, row, i);

        if (smsData != null) {
          processedData.add(smsData);
          _updateStats(stats, smsData);
        } else {
          stats.skippedRows++;
        }
      } catch (e) {
        AppLogger.debug('Failed to parse row ${i + 1}: $e');
        stats.errorRows++;
      }
    }

    final metadata = DatasetMetadata(
      totalRows: dataRows.length,
      processedRows: processedData.length,
      source: 'CSV Export',
      createdAt: DateTime.now(),
    );

    return _CSVParseResult(
      data: processedData,
      metadata: metadata,
      processingStats: stats,
    );
  }

  /// Parse individual CSV row
  ProcessedSMSData? _parseCSVRow(
    List<String> headers,
    List<dynamic> row,
    int rowIndex,
  ) {
    try {
      final data = <String, String>{};

      // Map row values to headers
      for (int i = 0; i < headers.length && i < row.length; i++) {
        data[headers[i]] = row[i]?.toString() ?? '';
      }

      // Extract required fields
      final smsId = data['SMS_ID'] ?? 'row_$rowIndex';
      final sender = data['SENDER'] ?? '';
      final smsBody = data['SMS_BODY'] ?? '';
      final smsTimestamp = _parseDateTime(data['SMS_TIMESTAMP']);

      if (smsBody.isEmpty) {
        return null; // Skip empty SMS bodies
      }

      // Extract parsed data
      final parsedAmount = _parseDouble(data['PARSED_AMOUNT']);
      final parsedTransactionType = data['PARSED_TRANSACTION_TYPE'] ?? '';
      final parsedAccountNumber = data['PARSED_ACCOUNT_NUMBER'] ?? '';
      final parsedMerchant = data['PARSED_MERCHANT'] ?? '';
      final parsedBankType = data['PARSED_BANK_TYPE'] ?? '';
      final parsedConfidence = _parseDouble(data['PARSED_CONFIDENCE']) ?? 0.0;

      // Extract predictions
      final predictedDebitCredit = data['PREDICTED_DEBIT_CREDIT'] ?? '';
      final predictedAccountLast4 = data['PREDICTED_ACCOUNT_LAST4'] ?? '';
      final predictedCategory = data['PREDICTED_CATEGORY'] ?? '';

      final requiresReview = data['REQUIRES_REVIEW']?.toLowerCase() == 'true';

      return ProcessedSMSData(
        smsId: smsId,
        sender: sender,
        smsBody: smsBody,
        smsTimestamp: smsTimestamp ?? DateTime.now(),
        originalParsing: OriginalParsingData(
          amount: parsedAmount,
          transactionType: parsedTransactionType,
          accountNumber: parsedAccountNumber,
          merchant: parsedMerchant,
          bankType: parsedBankType,
          confidence: parsedConfidence,
        ),
        predictions: LLMTransactionPrediction(
          debitCredit: predictedDebitCredit,
          accountLast4: predictedAccountLast4,
          predictedCategory: predictedCategory,
          confidence: parsedConfidence,
        ),
        requiresReview: requiresReview,
        additionalData: data,
      );
    } catch (e) {
      AppLogger.debug('Error parsing CSV row: $e');
      return null;
    }
  }

  /// Convert processed data to LLM training format
  Future<String> convertToLLMTrainingFormat(
    List<ProcessedSMSData> data, {
    String? outputPath,
    bool includeMetadata = true,
  }) async {
    try {
      final trainingSamples = data.map((smsData) {
        return LLMTrainingSample(
          id: smsData.smsId,
          inputText: smsData.smsBody,
          groundTruth: smsData.predictions,
          metadata: includeMetadata
              ? {
                  'sender': smsData.sender,
                  'timestamp': smsData.smsTimestamp.toIso8601String(),
                  'original_parsing': smsData.originalParsing.toJson(),
                  'requires_review': smsData.requiresReview,
                }
              : null,
          createdAt: smsData.smsTimestamp,
        );
      }).toList();

      final trainingData = {
        'metadata': {
          'export_timestamp': DateTime.now().toIso8601String(),
          'total_samples': trainingSamples.length,
          'format_version': '1.0',
          'purpose': 'LLM_TRAINING',
          'categories': TransactionCategories.defaultCategories,
        },
        'samples': trainingSamples.map((sample) => sample.toJson()).toList(),
      };

      final jsonContent = jsonEncode(trainingData);

      if (outputPath != null) {
        final file = File(outputPath);
        await file.writeAsString(jsonContent);
        AppLogger.info('LLM training data exported to: $outputPath');
      }

      return jsonContent;
    } catch (e) {
      AppLogger.error('Failed to convert to LLM training format: $e');
      rethrow;
    }
  }

  /// Filter data for specific criteria
  List<ProcessedSMSData> filterData(
    List<ProcessedSMSData> data, {
    List<String>? allowedCategories,
    double? minConfidence,
    bool? requiresReview,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return data.where((smsData) {
      // Category filter
      if (allowedCategories != null && allowedCategories.isNotEmpty) {
        if (!allowedCategories.contains(
          smsData.predictions.predictedCategory,
        )) {
          return false;
        }
      }

      // Confidence filter
      if (minConfidence != null) {
        if (smsData.predictions.confidence < minConfidence) {
          return false;
        }
      }

      // Review requirement filter
      if (requiresReview != null) {
        if (smsData.requiresReview != requiresReview) {
          return false;
        }
      }

      // Date range filter
      if (startDate != null && smsData.smsTimestamp.isBefore(startDate)) {
        return false;
      }
      if (endDate != null && smsData.smsTimestamp.isAfter(endDate)) {
        return false;
      }

      return true;
    }).toList();
  }

  /// Analyze data quality and provide insights
  DataQualityReport analyzeDataQuality(List<ProcessedSMSData> data) {
    final report = DataQualityReport();

    report.totalRecords = data.length;

    for (final smsData in data) {
      // Count by category
      final category = smsData.predictions.predictedCategory;
      report.categoryDistribution[category] =
          (report.categoryDistribution[category] ?? 0) + 1;

      // Count by debit/credit
      if (smsData.predictions.isDebit) {
        report.debitCount++;
      } else if (smsData.predictions.isCredit) {
        report.creditCount++;
      } else {
        report.unknownTypeCount++;
      }

      // Confidence analysis
      final confidence = smsData.predictions.confidence;
      if (confidence >= 0.8) {
        report.highConfidenceCount++;
      } else if (confidence >= 0.5) {
        report.mediumConfidenceCount++;
      } else {
        report.lowConfidenceCount++;
      }

      // Review requirement
      if (smsData.requiresReview) {
        report.needsReviewCount++;
      }

      // Missing data analysis
      if (smsData.predictions.accountLast4 == 'UNKNOWN') {
        report.missingAccountCount++;
      }

      if (smsData.originalParsing.amount == null) {
        report.missingAmountCount++;
      }
    }

    return report;
  }

  /// Generate data augmentation suggestions
  List<String> generateAugmentationSuggestions(DataQualityReport report) {
    final suggestions = <String>[];

    // Category imbalance
    final totalCategorized = report.categoryDistribution.values.fold(
      0,
      (sum, count) => sum + count,
    );

    for (final entry in report.categoryDistribution.entries) {
      final percentage = (entry.value / totalCategorized) * 100;
      if (percentage < 5) {
        suggestions.add(
          'Category "${entry.key}" is underrepresented (${percentage.toStringAsFixed(1)}%). '
          'Consider collecting more samples for this category.',
        );
      }
    }

    // Debit/Credit imbalance
    final debitPercentage = (report.debitCount / report.totalRecords) * 100;
    if (debitPercentage < 30 || debitPercentage > 70) {
      suggestions.add(
        'Debit/Credit distribution is imbalanced (${debitPercentage.toStringAsFixed(1)}% debit). '
        'Consider balancing the dataset.',
      );
    }

    // Low confidence data
    final lowConfidencePercentage =
        (report.lowConfidenceCount / report.totalRecords) * 100;
    if (lowConfidencePercentage > 20) {
      suggestions.add(
        '${lowConfidencePercentage.toStringAsFixed(1)}% of data has low confidence. '
        'Consider manual review and labeling.',
      );
    }

    // Missing data
    if (report.missingAccountCount > 0) {
      suggestions.add(
        '${report.missingAccountCount} records have missing account information. '
        'Consider improving account number extraction.',
      );
    }

    return suggestions;
  }

  /// Helper methods
  DateTime? _parseDateTime(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return DateTime.parse(dateStr);
    } catch (e) {
      return null;
    }
  }

  double? _parseDouble(String? valueStr) {
    if (valueStr == null || valueStr.isEmpty) return null;
    try {
      return double.parse(valueStr);
    } catch (e) {
      return null;
    }
  }

  void _updateStats(ProcessingStats stats, ProcessedSMSData smsData) {
    stats.processedRows++;

    if (smsData.predictions.confidence >= 0.8) {
      stats.highConfidenceRows++;
    }

    if (smsData.requiresReview) {
      stats.reviewRequiredRows++;
    }
  }
}

/// Result of CSV processing operation
class CSVProcessingResult {
  final bool success;
  final String? error;
  final List<ProcessedSMSData>? data;
  final DatasetMetadata? metadata;
  final ProcessingStats? processingStats;

  CSVProcessingResult({
    required this.success,
    this.error,
    this.data,
    this.metadata,
    this.processingStats,
  });
}

/// Internal class for CSV parse result
class _CSVParseResult {
  final List<ProcessedSMSData> data;
  final DatasetMetadata metadata;
  final ProcessingStats processingStats;

  _CSVParseResult({
    required this.data,
    required this.metadata,
    required this.processingStats,
  });
}

/// Processed SMS data structure
class ProcessedSMSData {
  final String smsId;
  final String sender;
  final String smsBody;
  final DateTime smsTimestamp;
  final OriginalParsingData originalParsing;
  final LLMTransactionPrediction predictions;
  final bool requiresReview;
  final Map<String, String> additionalData;

  ProcessedSMSData({
    required this.smsId,
    required this.sender,
    required this.smsBody,
    required this.smsTimestamp,
    required this.originalParsing,
    required this.predictions,
    required this.requiresReview,
    required this.additionalData,
  });

  Map<String, dynamic> toJson() {
    return {
      'sms_id': smsId,
      'sender': sender,
      'sms_body': smsBody,
      'sms_timestamp': smsTimestamp.toIso8601String(),
      'original_parsing': originalParsing.toJson(),
      'predictions': predictions.toJson(),
      'requires_review': requiresReview,
      'additional_data': additionalData,
    };
  }
}

/// Original parsing data from the app
class OriginalParsingData {
  final double? amount;
  final String transactionType;
  final String accountNumber;
  final String merchant;
  final String bankType;
  final double confidence;

  OriginalParsingData({
    this.amount,
    required this.transactionType,
    required this.accountNumber,
    required this.merchant,
    required this.bankType,
    required this.confidence,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'transaction_type': transactionType,
      'account_number': accountNumber,
      'merchant': merchant,
      'bank_type': bankType,
      'confidence': confidence,
    };
  }
}

/// Dataset metadata
class DatasetMetadata {
  final int totalRows;
  final int processedRows;
  final String source;
  final DateTime createdAt;

  DatasetMetadata({
    required this.totalRows,
    required this.processedRows,
    required this.source,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'total_rows': totalRows,
      'processed_rows': processedRows,
      'source': source,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Processing statistics
class ProcessingStats {
  int processedRows = 0;
  int skippedRows = 0;
  int errorRows = 0;
  int highConfidenceRows = 0;
  int reviewRequiredRows = 0;

  Map<String, dynamic> toJson() {
    return {
      'processed_rows': processedRows,
      'skipped_rows': skippedRows,
      'error_rows': errorRows,
      'high_confidence_rows': highConfidenceRows,
      'review_required_rows': reviewRequiredRows,
    };
  }
}

/// Data quality analysis report
class DataQualityReport {
  int totalRecords = 0;
  int debitCount = 0;
  int creditCount = 0;
  int unknownTypeCount = 0;
  int highConfidenceCount = 0;
  int mediumConfidenceCount = 0;
  int lowConfidenceCount = 0;
  int needsReviewCount = 0;
  int missingAccountCount = 0;
  int missingAmountCount = 0;
  Map<String, int> categoryDistribution = {};

  Map<String, dynamic> toJson() {
    return {
      'total_records': totalRecords,
      'debit_count': debitCount,
      'credit_count': creditCount,
      'unknown_type_count': unknownTypeCount,
      'high_confidence_count': highConfidenceCount,
      'medium_confidence_count': mediumConfidenceCount,
      'low_confidence_count': lowConfidenceCount,
      'needs_review_count': needsReviewCount,
      'missing_account_count': missingAccountCount,
      'missing_amount_count': missingAmountCount,
      'category_distribution': categoryDistribution,
    };
  }
}
