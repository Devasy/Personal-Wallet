/// Models for LLM integration and training
/// These models define the structure for LLM processing of SMS transactions

/// LLM prediction result for SMS transaction analysis
class LLMTransactionPrediction {
  final String debitCredit;
  final String accountLast4;
  final String predictedCategory;
  final double confidence;
  final Map<String, dynamic>? additionalFeatures;

  const LLMTransactionPrediction({
    required this.debitCredit,
    required this.accountLast4,
    required this.predictedCategory,
    required this.confidence,
    this.additionalFeatures,
  });

  factory LLMTransactionPrediction.fromJson(Map<String, dynamic> json) {
    return LLMTransactionPrediction(
      debitCredit: json['debit_credit'] ?? 'UNKNOWN',
      accountLast4: json['account_last4'] ?? 'UNKNOWN',
      predictedCategory: json['predicted_category'] ?? 'OTHERS',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      additionalFeatures: json['additional_features'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'debit_credit': debitCredit,
      'account_last4': accountLast4,
      'predicted_category': predictedCategory,
      'confidence': confidence,
      'additional_features': additionalFeatures,
    };
  }

  /// Check if prediction is valid
  bool get isValid {
    return debitCredit != 'UNKNOWN' &&
        accountLast4 != 'UNKNOWN' &&
        accountLast4.length == 4 &&
        confidence > 0.5;
  }

  /// Check if this is a debit transaction
  bool get isDebit => debitCredit.toUpperCase() == 'DEBIT';

  /// Check if this is a credit transaction
  bool get isCredit => debitCredit.toUpperCase() == 'CREDIT';
}

/// Training sample for LLM model
class LLMTrainingSample {
  final String id;
  final String inputText;
  final LLMTransactionPrediction groundTruth;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  const LLMTrainingSample({
    required this.id,
    required this.inputText,
    required this.groundTruth,
    this.metadata,
    required this.createdAt,
  });

  factory LLMTrainingSample.fromJson(Map<String, dynamic> json) {
    return LLMTrainingSample(
      id: json['id'],
      inputText: json['input'],
      groundTruth: LLMTransactionPrediction.fromJson(json['labels']),
      metadata: json['metadata'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'input': inputText,
      'labels': groundTruth.toJson(),
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// LLM model configuration
class LLMModelConfig {
  final String modelName;
  final String modelPath;
  final ModelType modelType;
  final Map<String, dynamic> parameters;
  final List<String> supportedCategories;
  final double confidenceThreshold;

  const LLMModelConfig({
    required this.modelName,
    required this.modelPath,
    required this.modelType,
    required this.parameters,
    required this.supportedCategories,
    this.confidenceThreshold = 0.7,
  });

  factory LLMModelConfig.fromJson(Map<String, dynamic> json) {
    return LLMModelConfig(
      modelName: json['model_name'],
      modelPath: json['model_path'],
      modelType: ModelType.values.firstWhere(
        (e) => e.toString().split('.').last == json['model_type'],
        orElse: () => ModelType.tflite,
      ),
      parameters: json['parameters'] ?? {},
      supportedCategories: List<String>.from(
        json['supported_categories'] ?? [],
      ),
      confidenceThreshold: (json['confidence_threshold'] ?? 0.7).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'model_name': modelName,
      'model_path': modelPath,
      'model_type': modelType.toString().split('.').last,
      'parameters': parameters,
      'supported_categories': supportedCategories,
      'confidence_threshold': confidenceThreshold,
    };
  }
}

/// Supported model types
enum ModelType {
  tflite, // TensorFlow Lite for mobile
  onnx, // ONNX format
  pytorch, // PyTorch mobile
  tensorflow, // TensorFlow mobile
}

/// LLM inference request
class LLMInferenceRequest {
  final String smsText;
  final String? senderId;
  final DateTime? timestamp;
  final Map<String, dynamic>? context;

  const LLMInferenceRequest({
    required this.smsText,
    this.senderId,
    this.timestamp,
    this.context,
  });

  Map<String, dynamic> toJson() {
    return {
      'sms_text': smsText,
      'sender_id': senderId,
      'timestamp': timestamp?.toIso8601String(),
      'context': context,
    };
  }
}

/// LLM inference response
class LLMInferenceResponse {
  final LLMTransactionPrediction prediction;
  final bool success;
  final String? error;
  final int processingTimeMs;
  final String modelVersion;

  const LLMInferenceResponse({
    required this.prediction,
    required this.success,
    this.error,
    required this.processingTimeMs,
    required this.modelVersion,
  });

  factory LLMInferenceResponse.fromJson(Map<String, dynamic> json) {
    return LLMInferenceResponse(
      prediction: LLMTransactionPrediction.fromJson(json['prediction']),
      success: json['success'] ?? false,
      error: json['error'],
      processingTimeMs: json['processing_time_ms'] ?? 0,
      modelVersion: json['model_version'] ?? 'unknown',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'prediction': prediction.toJson(),
      'success': success,
      'error': error,
      'processing_time_ms': processingTimeMs,
      'model_version': modelVersion,
    };
  }
}

/// Training dataset metadata
class TrainingDatasetMetadata {
  final String datasetId;
  final String name;
  final String description;
  final int totalSamples;
  final int debitSamples;
  final int creditSamples;
  final Map<String, int> categoryCounts;
  final DateTime createdAt;
  final DateTime? lastModified;
  final String version;

  const TrainingDatasetMetadata({
    required this.datasetId,
    required this.name,
    required this.description,
    required this.totalSamples,
    required this.debitSamples,
    required this.creditSamples,
    required this.categoryCounts,
    required this.createdAt,
    this.lastModified,
    required this.version,
  });

  factory TrainingDatasetMetadata.fromJson(Map<String, dynamic> json) {
    return TrainingDatasetMetadata(
      datasetId: json['dataset_id'],
      name: json['name'],
      description: json['description'],
      totalSamples: json['total_samples'],
      debitSamples: json['debit_samples'],
      creditSamples: json['credit_samples'],
      categoryCounts: Map<String, int>.from(json['category_counts'] ?? {}),
      createdAt: DateTime.parse(json['created_at']),
      lastModified: json['last_modified'] != null
          ? DateTime.parse(json['last_modified'])
          : null,
      version: json['version'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dataset_id': datasetId,
      'name': name,
      'description': description,
      'total_samples': totalSamples,
      'debit_samples': debitSamples,
      'credit_samples': creditSamples,
      'category_counts': categoryCounts,
      'created_at': createdAt.toIso8601String(),
      'last_modified': lastModified?.toIso8601String(),
      'version': version,
    };
  }

  /// Get balance between debit and credit samples
  double get debitCreditBalance {
    if (totalSamples == 0) return 0.0;
    return (debitSamples - creditSamples).abs() / totalSamples;
  }

  /// Check if dataset is balanced
  bool get isBalanced => debitCreditBalance < 0.2; // Less than 20% imbalance
}

/// Feature extraction configuration
class FeatureExtractionConfig {
  final bool extractMerchantName;
  final bool extractAmountFeatures;
  final bool extractTimeFeatures;
  final bool extractSenderFeatures;
  final bool extractKeywordFeatures;
  final List<String> customKeywords;
  final Map<String, dynamic> parameters;

  const FeatureExtractionConfig({
    this.extractMerchantName = true,
    this.extractAmountFeatures = true,
    this.extractTimeFeatures = true,
    this.extractSenderFeatures = true,
    this.extractKeywordFeatures = true,
    this.customKeywords = const [],
    this.parameters = const {},
  });

  factory FeatureExtractionConfig.fromJson(Map<String, dynamic> json) {
    return FeatureExtractionConfig(
      extractMerchantName: json['extract_merchant_name'] ?? true,
      extractAmountFeatures: json['extract_amount_features'] ?? true,
      extractTimeFeatures: json['extract_time_features'] ?? true,
      extractSenderFeatures: json['extract_sender_features'] ?? true,
      extractKeywordFeatures: json['extract_keyword_features'] ?? true,
      customKeywords: List<String>.from(json['custom_keywords'] ?? []),
      parameters: json['parameters'] ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'extract_merchant_name': extractMerchantName,
      'extract_amount_features': extractAmountFeatures,
      'extract_time_features': extractTimeFeatures,
      'extract_sender_features': extractSenderFeatures,
      'extract_keyword_features': extractKeywordFeatures,
      'custom_keywords': customKeywords,
      'parameters': parameters,
    };
  }
}

/// Pre-defined transaction categories for training
class TransactionCategories {
  static const List<String> defaultCategories = [
    'FOOD', // Food delivery, restaurants
    'SHOPPING', // E-commerce, retail
    'TRANSPORTATION', // Uber, Ola, taxi, fuel
    'ENTERTAINMENT', // Movies, games, subscriptions
    'UTILITIES', // Electricity, water, gas, internet
    'HEALTHCARE', // Medical, pharmacy, hospital
    'EDUCATION', // School fees, courses, books
    'INVESTMENT', // Mutual funds, stocks, insurance
    'SALARY', // Salary credit, bonus
    'CASH', // ATM withdrawals
    'TRANSFER', // Bank transfers, UPI to friends
    'BILLS', // Credit card bills, loan EMI
    'TRAVEL', // Flight, hotel, travel bookings
    'GROCERY', // Supermarket, grocery stores
    'INCOME', // Other income sources
    'OTHERS', // Miscellaneous transactions
  ];

  /// Get category keywords for training
  static Map<String, List<String>> getCategoryKeywords() {
    return {
      'FOOD': [
        'zomato',
        'swiggy',
        'food',
        'restaurant',
        'cafe',
        'pizza',
        'delivery',
      ],
      'SHOPPING': [
        'amazon',
        'flipkart',
        'myntra',
        'shopping',
        'purchase',
        'order',
      ],
      'TRANSPORTATION': [
        'uber',
        'ola',
        'rapido',
        'taxi',
        'metro',
        'fuel',
        'petrol',
      ],
      'ENTERTAINMENT': [
        'netflix',
        'prime',
        'spotify',
        'movie',
        'game',
        'youtube',
      ],
      'UTILITIES': [
        'electricity',
        'water',
        'gas',
        'internet',
        'broadband',
        'utility',
      ],
      'HEALTHCARE': [
        'medical',
        'hospital',
        'pharmacy',
        'doctor',
        'medicine',
        'health',
      ],
      'EDUCATION': ['school', 'college', 'course', 'book', 'education', 'fees'],
      'INVESTMENT': [
        'mutual',
        'fund',
        'sip',
        'insurance',
        'policy',
        'investment',
      ],
      'SALARY': ['salary', 'pay', 'bonus', 'increment', 'wage'],
      'CASH': ['atm', 'cash', 'withdrawal'],
      'TRANSFER': ['transfer', 'upi', 'friend', 'family', 'person'],
      'BILLS': ['bill', 'emi', 'loan', 'credit', 'payment'],
      'TRAVEL': ['flight', 'hotel', 'booking', 'travel', 'trip'],
      'GROCERY': ['grocery', 'supermarket', 'vegetables', 'milk', 'store'],
    };
  }
}
