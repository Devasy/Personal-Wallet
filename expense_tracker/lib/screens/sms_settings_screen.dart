import 'package:flutter/material.dart';
import '../models/bank_sms_pattern.dart';
import '../services/sms_service.dart';
import '../services/sms_export_service.dart';
import '../utils/logger.dart';

class SmsSettingsScreen extends StatefulWidget {
  const SmsSettingsScreen({super.key});

  @override
  State<SmsSettingsScreen> createState() => _SmsSettingsScreenState();
}

class _SmsSettingsScreenState extends State<SmsSettingsScreen> {
  final SmsService _smsService = SmsService();
  final SmsExportService _exportService = SmsExportService();

  bool _isLoading = true;
  bool _hasPermission = false;
  bool _smsParsingEnabled = false;
  bool _autoCreateTransactions = false;
  bool _backgroundProcessing = false;
  double _minAmountThreshold = 1.0;
  List<BankType> _enabledBanks = [];
  Map<String, dynamic>? _parsingStats;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);

    try {
      final status = await _smsService.initialize();
      final settings = await _smsService.getSettings();

      setState(() {
        _hasPermission = status['hasPermission'] as bool;
        _smsParsingEnabled = settings['smsParsingEnabled'] as bool;
        _autoCreateTransactions = settings['autoCreateTransactions'] as bool;
        _backgroundProcessing = settings['backgroundProcessingEnabled'] as bool;
        _minAmountThreshold = settings['minAmountThreshold'] as double;

        // Convert strings back to BankType enums
        final bankStrings = List<String>.from(settings['enabledBanks'] as List);
        _enabledBanks = bankStrings
            .map(
              (str) => BankType.values.firstWhere(
                (b) => b.toString() == str,
                orElse: () => BankType.other,
              ),
            )
            .toList();

        _isLoading = false;
      });

      if (_hasPermission && _smsParsingEnabled) {
        _loadParsingStats();
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to load settings: $e');
    }
  }

  Future<void> _loadParsingStats() async {
    try {
      final stats = await _smsService.getParsingStats();
      setState(() => _parsingStats = stats);
    } catch (e) {
      AppLogger.error('Failed to load parsing stats', e);
    }
  }

  Future<void> _requestPermission() async {
    final granted = await _smsService.requestPermissions();
    if (granted) {
      setState(() => _hasPermission = true);
      _showSuccess('SMS permission granted!');
    } else {
      _showError('SMS permission is required for this feature');
    }
  }

  Future<void> _toggleSmsService(bool enabled) async {
    if (enabled && !_hasPermission) {
      await _requestPermission();
      if (!_hasPermission) return;
    }

    try {
      if (enabled) {
        await _smsService.enableSmsService();
      } else {
        await _smsService.disableSmsService();
      }

      setState(() => _smsParsingEnabled = enabled);

      if (enabled) {
        _loadParsingStats();
        _showSuccess('SMS parsing enabled');
      } else {
        _showSuccess('SMS parsing disabled');
      }
    } catch (e) {
      _showError('Failed to update SMS service: $e');
    }
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    try {
      final currentSettings = await _smsService.getSettings();
      currentSettings[key] = value;
      await _smsService.updateSettings(currentSettings);

      switch (key) {
        case 'autoCreateTransactions':
          setState(() => _autoCreateTransactions = value);
          break;
        case 'backgroundProcessingEnabled':
          setState(() => _backgroundProcessing = value);
          break;
        case 'minAmountThreshold':
          setState(() => _minAmountThreshold = value);
          break;
        case 'enabledBanks':
          // Convert strings back to BankType enums
          final bankStrings = List<String>.from(value as List);
          setState(
            () => _enabledBanks = bankStrings
                .map(
                  (str) => BankType.values.firstWhere(
                    (b) => b.toString() == str,
                    orElse: () => BankType.other,
                  ),
                )
                .toList(),
          );
          break;
      }
    } catch (e) {
      _showError('Failed to update setting: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SMS Settings'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadSettings,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildPermissionSection(),
                  const SizedBox(height: 20),
                  _buildMainSettingsSection(),
                  if (_smsParsingEnabled) ...[
                    const SizedBox(height: 20),
                    _buildAdvancedSettingsSection(),
                    const SizedBox(height: 20),
                    _buildBankSettingsSection(),
                    const SizedBox(height: 20),
                    _buildExportSection(),
                    if (_parsingStats != null) ...[
                      const SizedBox(height: 20),
                      _buildStatsSection(),
                    ],
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildPermissionSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _hasPermission ? Icons.check_circle : Icons.warning,
                  color: _hasPermission ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'SMS Permissions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _hasPermission
                  ? 'SMS reading permission is granted'
                  : 'SMS reading permission is required to automatically import transactions',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (!_hasPermission) ...[
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _requestPermission,
                child: const Text('Grant Permission'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMainSettingsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SMS Transaction Import',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Enable SMS Parsing'),
              subtitle: const Text(
                'Automatically read and parse bank SMS messages',
              ),
              value: _smsParsingEnabled,
              onChanged: _hasPermission ? _toggleSmsService : null,
            ),
            if (_smsParsingEnabled) ...[
              SwitchListTile(
                title: const Text('Auto-create Transactions'),
                subtitle: const Text(
                  'Automatically add parsed transactions to your account',
                ),
                value: _autoCreateTransactions,
                onChanged: (value) =>
                    _updateSetting('autoCreateTransactions', value),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAdvancedSettingsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Advanced Settings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Minimum Amount Threshold'),
              subtitle: Text(
                'Only process transactions above ₹${_minAmountThreshold.toStringAsFixed(0)}',
              ),
              trailing: SizedBox(
                width: 100,
                child: TextFormField(
                  initialValue: _minAmountThreshold.toStringAsFixed(0),
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  onFieldSubmitted: (value) {
                    final amount = double.tryParse(value) ?? 1.0;
                    _updateSetting('minAmountThreshold', amount);
                  },
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('Background Processing'),
              subtitle: const Text('Process SMS messages in the background'),
              value: _backgroundProcessing,
              onChanged: (value) =>
                  _updateSetting('backgroundProcessingEnabled', value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankSettingsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enabled Banks',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Select which banks to monitor for SMS transactions',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            ...BankType.values.map(
              (bank) => CheckboxListTile(
                title: Text(_getBankDisplayName(bank)),
                value: _enabledBanks.contains(bank),
                onChanged: (enabled) {
                  final newEnabledBanks = List<BankType>.from(_enabledBanks);
                  if (enabled == true) {
                    newEnabledBanks.add(bank);
                  } else {
                    newEnabledBanks.remove(bank);
                  }
                  // Convert to strings for settings service
                  final bankStrings = newEnabledBanks
                      .map((b) => b.toString())
                      .toList();
                  _updateSetting('enabledBanks', bankStrings);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    if (_parsingStats == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Parsing Statistics',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            _buildStatRow('Total Messages', _parsingStats!['totalMessages']),
            _buildStatRow('Bank Messages', _parsingStats!['bankMessages']),
            _buildStatRow(
              'Parsed Transactions',
              _parsingStats!['parsedTransactions'],
            ),
            _buildStatRow('High Confidence', _parsingStats!['highConfidence']),
            _buildStatRow('Needs Review', _parsingStats!['needsReview']),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadParsingStats,
              child: const Text('Refresh Stats'),
            ),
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

  String _getBankDisplayName(BankType bank) {
    switch (bank) {
      case BankType.sbi:
        return 'State Bank of India';
      case BankType.hdfc:
        return 'HDFC Bank';
      case BankType.icici:
        return 'ICICI Bank';
      case BankType.axis:
        return 'Axis Bank';
      case BankType.kotak:
        return 'Kotak Mahindra Bank';
      case BankType.pnb:
        return 'Punjab National Bank';
      case BankType.bob:
        return 'Bank of Baroda';
      case BankType.canara:
        return 'Canara Bank';
      case BankType.union:
        return 'Union Bank';
      case BankType.rbl:
        return 'RBL Bank';
      case BankType.other:
        return 'Other Banks';
    }
  }

  Widget _buildExportSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.download),
                const SizedBox(width: 8),
                Text(
                  'Export SMS Data',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Export detected SMS transactions for analysis and LLM training',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),

            // Export options
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _exportData(ExportFormat.csv),
                    icon: const Icon(Icons.table_chart),
                    label: const Text('Export CSV'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _exportData(ExportFormat.json),
                    icon: const Icon(Icons.code),
                    label: const Text('Export JSON'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // LLM Training export
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _exportForLLMTraining,
                icon: const Icon(Icons.psychology),
                label: const Text('Export for LLM Training'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Theme.of(context).colorScheme.onSecondary,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Export options
            _buildExportOptions(),

            const SizedBox(height: 16),

            // Recent exports
            _buildRecentExports(),
          ],
        ),
      ),
    );
  }

  Widget _buildExportOptions() {
    return ExpansionTile(
      title: const Text('Export Options'),
      leading: const Icon(Icons.settings),
      children: [
        ListTile(
          title: const Text('Export all historical data'),
          subtitle: const Text('Include all SMS transactions'),
          trailing: Switch(
            value: _exportAllData,
            onChanged: (value) => setState(() => _exportAllData = value),
          ),
        ),
        if (!_exportAllData) ...[
          ListTile(
            title: const Text('Days to export'),
            subtitle: Text('Export data from last $_exportDays days'),
            trailing: SizedBox(
              width: 80,
              child: TextFormField(
                initialValue: _exportDays.toString(),
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                onFieldSubmitted: (value) {
                  final days = int.tryParse(value) ?? 30;
                  setState(() => _exportDays = days);
                },
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRecentExports() {
    return ExpansionTile(
      title: const Text('Recent Exports'),
      leading: const Icon(Icons.history),
      children: [
        ListTile(
          title: const Text('Manage exported files'),
          subtitle: const Text('View and delete previous exports'),
          trailing: const Icon(Icons.folder),
          onTap: _showExportedFiles,
        ),
      ],
    );
  }

  // Export functionality
  bool _exportAllData = false;
  int _exportDays = 30;
  bool _isExporting = false;

  Future<void> _exportData(ExportFormat format) async {
    if (_isExporting) return;

    setState(() => _isExporting = true);

    try {
      ExportResult result;

      if (format == ExportFormat.csv) {
        result = await _exportService.exportToCSV(
          daysBack: _exportAllData ? null : _exportDays,
        );
      } else {
        result = await _exportService.exportToJSON(
          daysBack: _exportAllData ? null : _exportDays,
        );
      }

      if (result.success) {
        _showExportSuccess(result);
      } else {
        _showError(result.message);
      }
    } catch (e) {
      _showError('Export failed: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _exportForLLMTraining() async {
    if (_isExporting) return;

    setState(() => _isExporting = true);

    try {
      final result = await _exportService.exportForLLMTraining(
        daysBack: _exportAllData ? null : _exportDays,
      );

      if (result.success) {
        _showLLMTrainingExportSuccess(result);
      } else {
        _showError(result.message);
      }
    } catch (e) {
      _showError('LLM training export failed: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  void _showExportSuccess(ExportResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Export Successful'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(result.message),
            const SizedBox(height: 8),
            if (result.recordCount != null)
              Text('Records exported: ${result.recordCount}'),
            if (result.filePath != null) ...[
              const SizedBox(height: 8),
              Text(
                'File saved to: ${result.filePath}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showLLMTrainingExportSuccess(ExportResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.psychology, color: Colors.blue),
            SizedBox(width: 8),
            Text('LLM Training Export'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(result.message),
            const SizedBox(height: 12),
            if (result.recordCount != null)
              Text('Records exported: ${result.recordCount}'),
            const SizedBox(height: 12),
            const Text(
              'Next steps:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text('1. Transfer the file to your computer'),
            const Text('2. Use LLM tools like Gemma 3:4b for labeling'),
            const Text('3. Train a model for local inference'),
            const SizedBox(height: 8),
            if (result.filePath != null)
              Text(
                'File: ${result.filePath}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Future<void> _showExportedFiles() async {
    try {
      final exportedFiles = await _exportService.getExportedFiles();

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Exported Files'),
          content: SizedBox(
            width: double.maxFinite,
            child: exportedFiles.isEmpty
                ? const Text('No exported files found')
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: exportedFiles.length,
                    itemBuilder: (context, index) {
                      final file = exportedFiles[index];
                      return ListTile(
                        leading: Icon(
                          file.format == ExportFormat.csv
                              ? Icons.table_chart
                              : Icons.code,
                        ),
                        title: Text(file.name),
                        subtitle: Text(
                          '${file.formattedSize} • ${_formatDate(file.createdAt)}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteExportedFile(file),
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      _showError('Failed to load exported files: $e');
    }
  }

  Future<void> _deleteExportedFile(ExportedFile file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File'),
        content: Text('Are you sure you want to delete ${file.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await _exportService.deleteExportedFile(file.path);
      if (success) {
        _showSuccess('File deleted successfully');
        // Refresh the file list if dialog is still open
        Navigator.of(context).pop();
        _showExportedFiles();
      } else {
        _showError('Failed to delete file');
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
