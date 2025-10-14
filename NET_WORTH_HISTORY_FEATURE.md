# Net Worth History Feature

## Overview
The Net Worth History feature provides users with comprehensive visualization and tracking of their financial progress over time. This feature automatically tracks daily net worth snapshots and presents them in an intuitive, motivational interface.

## Features Implemented

### 1. **Net Worth Snapshots**
- Automatic daily recording of total net worth
- Historical data calculation from existing transactions
- Accounts for both assets and debts in net worth calculation

### 2. **Interactive Chart**
- Beautiful gradient-filled line chart showing net worth progression
- Timeframe filters: **1M**, **6M**, **6 Months**, **All Time**
- Interactive tooltips showing exact values and dates
- Adaptive scaling for optimal visualization
- Smooth animations and curved lines

### 3. **Key Financial Milestones**
Three prominent cards displaying:
- **Growth this Month**: Shows monetary gain/loss and percentage change
- **All-Time High**: Displays peak net worth and the date achieved
- **Average Monthly Growth**: Calculates average growth over the last 6 months

### 4. **User Experience Enhancements**
- Tappable "You're currently worth" card on home screen
- Pull-to-refresh to update data
- Empty state with helpful guidance for new users
- Smooth navigation with Material Design 3 styling

## Technical Implementation

### Database Schema (v4)

#### New Table: `net_worth_snapshots`
```sql
CREATE TABLE net_worth_snapshots (
  id TEXT PRIMARY KEY,
  total_balance REAL NOT NULL,
  date INTEGER NOT NULL,
  account_breakdown TEXT
)
```

### New Files Created

1. **`lib/models/net_worth_snapshot.dart`**
   - `NetWorthSnapshot` class: Data model for snapshots
   - `NetWorthStatistics` class: Aggregated statistics and calculations

2. **`lib/screens/net_worth_history_screen.dart`**
   - Full-screen chart with timeframe filters
   - Milestone cards with key statistics
   - Interactive chart using `fl_chart` package

### Updated Files

1. **`lib/services/database_service.dart`** (v3 → v4)
   - `recordNetWorthSnapshot()`: Records daily snapshot
   - `getNetWorthSnapshots()`: Retrieves snapshots for date range
   - `getAllTimeHighNetWorth()`: Finds peak net worth
   - `getNetWorthStatistics()`: Calculates comprehensive statistics
   - `generateHistoricalSnapshots()`: One-time migration to backfill historical data

2. **`lib/widgets/net_worth_card.dart`**
   - Made entire card tappable with `InkWell`
   - Added navigation to Net Worth History screen
   - Added visual hint ("Tap to view history →")
   - Added arrow icon for better discoverability

## How It Works

### Automatic Snapshot Recording
1. When user opens Net Worth History screen, `recordNetWorthSnapshot()` is called
2. System checks if snapshot exists for today
3. If exists, updates it; if not, creates new snapshot
4. Calculates total balance across all accounts (assets - debts)

### Historical Data Generation
On first use, `generateHistoricalSnapshots()`:
1. Finds date of first transaction
2. Iterates through each day from first transaction to today
3. Calculates net worth for each day based on:
   - Account initial balances
   - All transactions up to that date
4. Creates snapshot for each day

### Statistics Calculation

#### Current Net Worth
```dart
currentNetWorth = Σ(active_accounts) - Σ(debt_accounts)
```

#### Growth This Month
```dart
startOfMonth = first snapshot of current month
growthThisMonth = currentNetWorth - startOfMonth.balance
growthPercentage = (growthThisMonth / startOfMonth.balance) × 100
```

#### Average Monthly Growth
```dart
snapshots = last 6 months of data
totalGrowth = currentNetWorth - snapshots.first.balance
monthsElapsed = number of months in range
averageGrowth = totalGrowth / monthsElapsed
```

## UI Components

### Timeframe Filters
- **1M**: Last 30 days of data
- **6M**: Last 6 months of data  
- **6 Months**: Same as 6M (alternate label)
- **All Time**: Complete history from first transaction

### Chart Features
- **Y-axis**: Net worth values with smart formatting (K, L, Cr)
- **X-axis**: Monthly labels distributed evenly
- **Gradient Fill**: Visual emphasis on growth area
- **Touch Interaction**: Tap any point to see exact value and date

### Milestone Cards

#### Growth This Month
- 📈 Green arrow: Positive growth
- 📉 Red arrow: Negative growth
- Shows absolute amount and percentage

#### All-Time High
- ⭐ Star icon
- Displays peak value and date (e.g., "Oct 25")
- Motivates users to reach new highs

#### Average Monthly Growth
- ⏰ Clock icon
- Shows average growth rate
- Helps track long-term financial trajectory

## Usage Flow

1. **User opens Home screen**
   - Sees current net worth in prominent card
   - Card displays "Tap to view history →"

2. **User taps Net Worth card**
   - Navigates to Net Worth History screen
   - System automatically records today's snapshot
   - On first visit, generates historical data

3. **User views chart**
   - Sees complete financial journey visualized
   - Can switch between timeframes (1M, 6M, All Time)
   - Taps data points to see exact values

4. **User reviews milestones**
   - Checks growth this month
   - Views all-time high achievement
   - Monitors average monthly growth

5. **User refreshes (pull down)**
   - Updates all data
   - Records new snapshot if needed
   - Recalculates statistics

## Smart Features

### Adaptive Currency Formatting
```dart
₹2,58,000    → ₹2.58L  (Lakhs)
₹1,25,00,000 → ₹1.25Cr (Crores)
₹5,500       → ₹5.5K   (Thousands)
```

### Performance Optimizations
- Indexed date column for fast queries
- Cached snapshots prevent repeated calculations
- Progressive loading for large datasets

### Data Integrity
- Prevents duplicate snapshots for same day
- Handles account deletions gracefully
- Accounts for both assets and liabilities

## Future Enhancements (Suggestions)

1. **Account Breakdown**
   - Show contribution of each account to net worth
   - Stacked area chart for multi-account view

2. **Goal Setting**
   - Set target net worth
   - Track progress to goal
   - Estimated time to reach goal

3. **Comparative Analysis**
   - Compare current month vs last month
   - Year-over-year growth comparison

4. **Export & Sharing**
   - Export data as CSV
   - Generate shareable achievement images
   - PDF reports

5. **Predictions**
   - ML-based net worth predictions
   - Trend analysis and forecasting
   - "If this continues, you'll reach X by Y"

## Testing Checklist

- [ ] Net Worth card on Home screen is tappable
- [ ] Navigation to Net Worth History works
- [ ] Chart displays correctly for all timeframes
- [ ] Milestones show accurate calculations
- [ ] Historical snapshots generated on first use
- [ ] Daily snapshots update correctly
- [ ] Pull-to-refresh updates data
- [ ] Empty state shows for new users
- [ ] Chart tooltips display correct values
- [ ] Currency formatting works for various amounts
- [ ] Debt accounts are subtracted from net worth
- [ ] All-time high tracks correctly

## Dependencies

- `fl_chart: ^0.69.2` - For beautiful line charts
- `intl: ^0.19.0` - For date formatting

## Database Migration

From version 3 to 4:
```sql
CREATE TABLE net_worth_snapshots (
  id TEXT PRIMARY KEY,
  total_balance REAL NOT NULL,
  date INTEGER NOT NULL,
  account_breakdown TEXT
);

CREATE INDEX idx_snapshots_date ON net_worth_snapshots (date DESC);
```

## API Reference

### DatabaseService Methods

```dart
// Record today's net worth snapshot
Future<void> recordNetWorthSnapshot()

// Get snapshots within date range
Future<List<NetWorthSnapshot>> getNetWorthSnapshots({
  DateTime? startDate,
  DateTime? endDate,
})

// Get peak net worth ever recorded
Future<NetWorthSnapshot?> getAllTimeHighNetWorth()

// Calculate comprehensive statistics
Future<NetWorthStatistics> getNetWorthStatistics()

// One-time: Generate historical data
Future<void> generateHistoricalSnapshots()
```

## Notes

- Snapshots are recorded at most once per day
- Historical generation runs only once (on first use)
- Net worth = (Assets) - (Debts)
- Chart adapts to any number of data points
- All calculations use converted amounts (primary currency)

---

**Version**: 1.0  
**Last Updated**: October 2025  
**Status**: ✅ Complete and Ready for Testing
