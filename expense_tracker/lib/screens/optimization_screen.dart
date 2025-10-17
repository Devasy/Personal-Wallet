import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../services/optimization_utils.dart';
import '../services/optimization_config.dart';
import '../utils/logger.dart';

/// Screen for testing and implementing database optimizations
/// Phase 1: Backup & Preparation
class OptimizationScreen extends StatefulWidget {
  const OptimizationScreen({super.key});

  @override
  State<OptimizationScreen> createState() => _OptimizationScreenState();
}

class _OptimizationScreenState extends State<OptimizationScreen> {
  final DatabaseService _dbService = DatabaseService();
  late OptimizationUtils _optimizationUtils;

  bool _isLoading = false;
  String _status = 'Ready to start optimization';
  Map<String, dynamic>? _phase1Results;
  Map<String, dynamic>? _dbStats;
  List<Map<String, dynamic>>? _backups;

  @override
  void initState() {
    super.initState();
    _optimizationUtils = OptimizationUtils(_dbService);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);

    try {
      final stats = await _optimizationUtils.getDatabaseStats();
      final backups = await _optimizationUtils.listBackups();

      setState(() {
        _dbStats = stats;
        _backups = backups;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = 'Error loading initial data: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _runPhase1() async {
    setState(() {
      _isLoading = true;
      _status = 'Running Phase 1: Backup & Preparation...';
    });

    try {
      final results = await _optimizationUtils.runPhase1Preparation();

      setState(() {
        _phase1Results = results;
        _status = results['success'] == true
            ? '✅ Phase 1 completed successfully!'
            : '❌ Phase 1 failed: ${results['error']}';
        _isLoading = false;
      });

      if (results['success'] == true) {
        _showSuccessDialog();
        await _loadInitialData(); // Refresh backups list
      }
    } catch (e, stackTrace) {
      AppLogger.error('Phase 1 failed', e, stackTrace);
      setState(() {
        _status = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _verifyTimestamps() async {
    setState(() => _isLoading = true);

    try {
      final results = await _optimizationUtils.verifyTimestampConsistency();

      setState(() {
        _isLoading = false;
      });

      _showTimestampResults(results);
    } catch (e) {
      setState(() {
        _status = 'Timestamp verification failed: $e';
        _isLoading = false;
      });
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('✅ Phase 1 Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Backup and preparation completed successfully!'),
            const SizedBox(height: 16),
            if (_phase1Results?['balanceVerification'] != null) ...[
              Text(
                'Accounts verified: ${_phase1Results!['balanceVerification']['validAccounts']}/${_phase1Results!['balanceVerification']['totalAccounts']}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (_phase1Results!['balanceVerification']['invalidAccounts'] > 0)
                Text(
                  '⚠️ Found ${_phase1Results!['balanceVerification']['invalidAccounts']} discrepancies',
                  style: const TextStyle(color: Colors.orange),
                ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showTimestampResults(Map<String, dynamic> results) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Timestamp Verification'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildResultRow('Future timestamps:', results['futureTimestamps']),
            _buildResultRow(
              'Old timestamps (< 2000):',
              results['oldTimestamps'],
            ),
            _buildResultRow('NULL timestamps:', results['nullTimestamps']),
            const SizedBox(height: 16),
            Text(
              results['hasIssues'] == true
                  ? '⚠️ Issues found - review required'
                  : '✅ No issues found',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: results['hasIssues'] == true
                    ? Colors.orange
                    : Colors.green,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: value > 0 ? Colors.orange : Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Optimization'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadInitialData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Status Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Status',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(_status),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Database Statistics
                  if (_dbStats != null) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '📊 Database Statistics',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildStatRow(
                              'Transactions',
                              _dbStats!['transactions'],
                            ),
                            _buildStatRow('Accounts', _dbStats!['accounts']),
                            _buildStatRow(
                              'Net Worth Snapshots',
                              _dbStats!['netWorthSnapshots'],
                            ),
                            _buildStatRow(
                              'Avg Txns/Account',
                              _dbStats!['avgTransactionsPerAccount'],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Optimization Config
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '⚙️ Optimization Config',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildConfigRow(
                            'Balance Optimization',
                            OptimizationConfig.useIncrementalBalance,
                          ),
                          _buildConfigRow(
                            'Net Worth Optimization',
                            OptimizationConfig.useIncrementalNetWorth,
                          ),
                          _buildConfigRow(
                            'Bulk Operation Mode',
                            OptimizationConfig.isBulkOperation,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Backups List
                  if (_backups != null && _backups!.isNotEmpty) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '💾 Backups (${_backups!.length})',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ..._backups!
                                .take(5)
                                .map(
                                  (backup) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.backup, size: 16),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            '${backup['date']} (${backup['sizeKB']} KB)',
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            if (_backups!.length > 5)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  '... and ${_backups!.length - 5} more',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Action Buttons
                  const Text(
                    'Phase 1: Backup & Preparation',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _runPhase1,
                    icon: const Icon(Icons.backup),
                    label: const Text('Run Phase 1 Preparation'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                  ),

                  const SizedBox(height: 8),

                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _verifyTimestamps,
                    icon: const Icon(Icons.access_time),
                    label: const Text('Verify Timestamps'),
                  ),

                  const SizedBox(height: 8),

                  OutlinedButton.icon(
                    onPressed: _isLoading
                        ? null
                        : () async {
                            final results = await _optimizationUtils
                                .verifyCurrentBalances();
                            setState(() {
                              _phase1Results = {'balanceVerification': results};
                            });
                            _showBalanceVerificationResults(results);
                          },
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Verify Balances Only'),
                  ),

                  const SizedBox(height: 24),

                  // Phase 1 Results
                  if (_phase1Results != null) ...[
                    Card(
                      color: Colors.green[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '✅ Phase 1 Results',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_phase1Results!['databaseBackup'] != null)
                              Text('✅ Database backed up'),
                            if (_phase1Results!['snapshotsBackup'] != null)
                              Text('✅ Snapshots exported'),
                            if (_phase1Results!['balanceVerification'] !=
                                null) ...[
                              Text(
                                '✅ Balances verified: ${_phase1Results!['balanceVerification']['validAccounts']}/${_phase1Results!['balanceVerification']['totalAccounts']}',
                              ),
                              if (_phase1Results!['balanceVerification']['invalidAccounts'] >
                                  0)
                                Text(
                                  '⚠️ ${_phase1Results!['balanceVerification']['invalidAccounts']} discrepancies found',
                                  style: const TextStyle(color: Colors.orange),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildStatRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigRow(String label, bool enabled) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Icon(
            enabled ? Icons.check_circle : Icons.cancel,
            color: enabled ? Colors.green : Colors.grey,
            size: 20,
          ),
        ],
      ),
    );
  }

  void _showBalanceVerificationResults(Map<String, dynamic> results) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Balance Verification'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Total Accounts: ${results['totalAccounts']}'),
              Text(
                'Valid: ${results['validAccounts']}',
                style: const TextStyle(color: Colors.green),
              ),
              if (results['invalidAccounts'] > 0) ...[
                Text(
                  'Invalid: ${results['invalidAccounts']}',
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Discrepancies:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                ...((results['discrepancies'] as List).map(
                  (d) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '${d['accountName']}: ${d['difference']}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                )),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
