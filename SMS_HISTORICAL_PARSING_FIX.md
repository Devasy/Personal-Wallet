# SMS Parsing Historical Messages Fix

## Problem
The SMS parsing service was limited to processing only messages from the last 30 days, preventing users from parsing older SMS messages (1+ years old) that contain valid transaction data.

## Root Cause
Multiple date filtering mechanisms were limiting SMS parsing:

1. **Hard-coded 30-day limit** in `SmsReaderService.getRecentBankSms()`
2. **Incremental processing** that only processed messages newer than `lastProcessedTime`
3. **Limited message counts** in some methods

## Solution
Updated the SMS parsing system to support configurable date ranges and historical message processing:

### Changes Made

#### 1. SmsReaderService Updates
- Modified `getRecentBankSms()` to accept optional `daysBack` parameter
- When `daysBack` is not provided, it processes ALL messages without date filtering
- Maintains backward compatibility

#### 2. SmsService Updates
- Updated `getRecentBankSms()` to support `daysBack` parameter
- Added new method `processAllSmsMessages()` for processing historical messages
- Added `resetLastProcessedTime()` method to allow reprocessing historical data
- Enhanced `_getRecentBankSms()` with date filtering options

#### 3. SmsReviewScreen Updates
- Modified `_loadData()` to support date range and "all messages" options
- Added parameters for historical message review

## Usage

### Processing All Historical Messages
```dart
final smsService = SmsService();

// Process ALL SMS messages (no date limit)
final allTransactions = await smsService.processAllSmsMessages();

// Process messages from last 365 days
final yearTransactions = await smsService.processAllSmsMessages(daysBack: 365);

// Process messages from last 30 days (original behavior)
final monthTransactions = await smsService.processAllSmsMessages(daysBack: 30);
```

### Getting Historical SMS Messages
```dart
// Get all bank SMS messages
final allBankSms = await smsService.getRecentBankSms();

// Get bank SMS from last 365 days
final yearBankSms = await smsService.getRecentBankSms(daysBack: 365);

// Get bank SMS from last 30 days with limit
final recentBankSms = await smsService.getRecentBankSms(limit: 50, daysBack: 30);
```

### Reset Processing State
```dart
// Reset to allow reprocessing all historical messages
await smsService.resetLastProcessedTime();

// Now processNewSmsMessages() will process everything again
final transactions = await smsService.processNewSmsMessages();
```

## Testing
Run the updated test file to verify the changes:
```bash
cd expense_tracker/tool
dart test_sms_parsing.dart
```

## Backward Compatibility
- All existing code continues to work unchanged
- Default behavior when no parameters are provided now processes ALL messages instead of just 30 days
- Added optional parameters maintain compatibility with existing calls

## Performance Considerations
- Processing all messages may take longer on devices with many SMS messages
- Consider using `limit` parameter for large datasets
- The `daysBack` parameter helps balance between historical coverage and performance

## Next Steps
Consider adding UI controls to allow users to:
1. Choose date range for SMS processing
2. Reset processing state to reprocess historical messages
3. View processing progress for large datasets
