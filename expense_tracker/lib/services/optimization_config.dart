import '../utils/logger.dart';

/// Configuration for database optimization features
/// Controls feature flags and optimization behavior
class OptimizationConfig {
  // Feature flags
  static bool useIncrementalBalance = false; // Start disabled for safety
  static bool useIncrementalNetWorth = false; // Start disabled for safety
  static bool skipForBulkOperations = true;
  static bool autoVerifyBalances = false; // Enable for debugging

  // Track if currently in bulk operation
  static bool _isBulkOperation = false;

  /// Check if incremental optimizations are enabled
  static bool get isEnabled => useIncrementalBalance || useIncrementalNetWorth;

  /// Check if currently in bulk operation mode
  static bool get isBulkOperation => _isBulkOperation;

  /// Enable bulk operation mode (skips incremental updates)
  static void startBulkOperation() {
    _isBulkOperation = true;
    AppLogger.info('🔧 Bulk operation mode enabled - optimizations paused');
  }

  /// Disable bulk operation mode
  static void endBulkOperation() {
    _isBulkOperation = false;
    AppLogger.info('🔧 Bulk operation mode disabled');
  }

  /// Enable balance optimization
  static void enableBalanceOptimization() {
    useIncrementalBalance = true;
    AppLogger.info('✅ Balance optimization enabled');
  }

  /// Disable balance optimization
  static void disableBalanceOptimization() {
    useIncrementalBalance = false;
    AppLogger.info('⚠️ Balance optimization disabled');
  }

  /// Enable net worth optimization
  static void enableNetWorthOptimization() {
    useIncrementalNetWorth = true;
    AppLogger.info('✅ Net worth optimization enabled');
  }

  /// Disable net worth optimization
  static void disableNetWorthOptimization() {
    useIncrementalNetWorth = false;
    AppLogger.info('⚠️ Net worth optimization disabled');
  }

  /// Enable all optimizations
  static void enableAll() {
    useIncrementalBalance = true;
    useIncrementalNetWorth = true;
    AppLogger.info('✅ All optimizations enabled');
  }

  /// Disable all optimizations (emergency rollback)
  static void disableAll() {
    useIncrementalBalance = false;
    useIncrementalNetWorth = false;
    AppLogger.warning('🚨 All optimizations disabled - emergency mode');
  }

  /// Get current configuration as map
  static Map<String, dynamic> getStatus() {
    return {
      'incrementalBalance': useIncrementalBalance,
      'incrementalNetWorth': useIncrementalNetWorth,
      'skipBulkOperations': skipForBulkOperations,
      'autoVerify': autoVerifyBalances,
      'bulkOperationActive': _isBulkOperation,
      'anyEnabled': isEnabled,
    };
  }

  /// Log current configuration
  static void logStatus() {
    final status = getStatus();
    AppLogger.info('📊 Optimization Configuration:');
    AppLogger.info(
      '   Balance Optimization: ${status['incrementalBalance'] ? '✅' : '❌'}',
    );
    AppLogger.info(
      '   Net Worth Optimization: ${status['incrementalNetWorth'] ? '✅' : '❌'}',
    );
    AppLogger.info(
      '   Skip Bulk Operations: ${status['skipBulkOperations'] ? '✅' : '❌'}',
    );
    AppLogger.info('   Auto Verify: ${status['autoVerify'] ? '✅' : '❌'}');
    AppLogger.info(
      '   Bulk Mode Active: ${status['bulkOperationActive'] ? '⚠️ YES' : 'No'}',
    );
  }
}
