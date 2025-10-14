# Personal Wallet - Database Schema & Operations Analysis

## Overview
**Database**: SQLite (`expense_tracker.db`)  
**Current Version**: 4  
**ORM/Library**: sqflite (Flutter)  
**Location**: `lib/services/database_service.dart`

---

## Database Schema (PlantUML)

### Visual Diagram
![Database Schema](database_schema.png)

*For editable version, see [database_schema.puml](database_schema.puml)*

### Schema Definition

```plantuml
@startuml Personal_Wallet_DB_Schema

!define TABLE(x) class x << (T,#FFAAAA) >>
!define PRIMARY_KEY(x) <b><u>x</u></b>
!define FOREIGN_KEY(x) <i>x</i>

' Define color scheme
skinparam class {
    BackgroundColor LightYellow
    BorderColor DarkSlateGray
    ArrowColor DarkSlateGray
}

' Core Tables
TABLE(currencies) {
    PRIMARY_KEY(code) : TEXT
    --
    name : TEXT NOT NULL
    symbol : TEXT NOT NULL
    exchange_rate : REAL DEFAULT 1.0
    is_primary : INTEGER DEFAULT 0
}

TABLE(accounts) {
    PRIMARY_KEY(id) : TEXT
    --
    name : TEXT NOT NULL
    type : TEXT NOT NULL
    balance : REAL DEFAULT 0
    initial_balance : REAL DEFAULT 0
    FOREIGN_KEY(currency_code) : TEXT DEFAULT 'USD'
    color : INTEGER NOT NULL
    created_at : INTEGER NOT NULL
    is_active : INTEGER DEFAULT 1
    is_debt : INTEGER DEFAULT 0
}

TABLE(transactions) {
    PRIMARY_KEY(id) : TEXT
    --
    FOREIGN_KEY(account_id) : TEXT NOT NULL
    description : TEXT NOT NULL
    amount : REAL NOT NULL
    FOREIGN_KEY(original_currency) : TEXT NOT NULL
    converted_amount : REAL NOT NULL
    category : TEXT NOT NULL
    for_whom : TEXT
    is_debit : INTEGER NOT NULL
    timestamp : INTEGER NOT NULL
    notes : TEXT
    receipt_path : TEXT
    income_source : TEXT
}

TABLE(categories) {
    PRIMARY_KEY(id) : TEXT
    --
    name : TEXT NOT NULL
    parent_category : TEXT
    icon_name : TEXT
    is_custom : INTEGER DEFAULT 0
}

' Budgeting Tables (v3)
TABLE(budgets) {
    PRIMARY_KEY(id) : TEXT
    --
    category : TEXT NOT NULL
    monthly_limit : REAL NOT NULL
    year : INTEGER NOT NULL
    month : INTEGER NOT NULL
    created_at : INTEGER NOT NULL
    is_active : INTEGER DEFAULT 1
}

' Gamification Tables (v3)
TABLE(user_points) {
    PRIMARY_KEY(id) : TEXT
    --
    user_id : TEXT NOT NULL
    total_points : INTEGER DEFAULT 0
    level : INTEGER DEFAULT 1
    last_updated : INTEGER NOT NULL
}

TABLE(achievements) {
    PRIMARY_KEY(id) : TEXT
    --
    user_id : TEXT NOT NULL
    type : TEXT NOT NULL
    title : TEXT NOT NULL
    description : TEXT NOT NULL
    points : INTEGER NOT NULL
    unlocked_at : INTEGER NOT NULL
    icon_name : TEXT NOT NULL
}

TABLE(challenges) {
    PRIMARY_KEY(id) : TEXT
    --
    title : TEXT NOT NULL
    description : TEXT NOT NULL
    target_value : INTEGER NOT NULL
    current_value : INTEGER DEFAULT 0
    reward_points : INTEGER NOT NULL
    start_date : INTEGER NOT NULL
    end_date : INTEGER NOT NULL
    is_completed : INTEGER DEFAULT 0
    type : TEXT NOT NULL
}

' Net Worth Tracking (v4)
TABLE(net_worth_snapshots) {
    PRIMARY_KEY(id) : TEXT
    --
    total_balance : REAL NOT NULL
    date : INTEGER NOT NULL
    account_breakdown : TEXT
}

' Define Relationships
accounts "1" -- "0..*" transactions : has
currencies "1" -- "0..*" accounts : uses
currencies "1" -- "0..*" transactions : original_currency
transactions "0..*" -- "0..1" categories : categorized_by
budgets "1" -- "0..*" categories : tracks
user_points "1" -- "0..*" achievements : earns
accounts "0..*" -- "0..*" net_worth_snapshots : contributes_to

' Add Indexes Note
note right of transactions
  **Indexes:**
  - idx_transactions_timestamp (DESC)
  - idx_transactions_account
  - idx_transactions_category
end note

note right of net_worth_snapshots
  **Index:**
  - idx_snapshots_date (DESC)
end note

@enduml
```

---

## Database Version History

### Version 1 (Initial)
- Core tables: currencies, accounts, transactions, categories

### Version 2
- Added `initial_balance` column to accounts table

### Version 3 (Budgeting & Gamification)
- Added tables: budgets, achievements, user_points, challenges
- Added `income_source` column to transactions table

### Version 4 (Net Worth Tracking)
- Added table: net_worth_snapshots
- Added index: idx_snapshots_date

---

## Most Frequent Database Operations

### 1. **Transaction Operations** (HIGH FREQUENCY)

#### Insert Transaction
```dart
insertTransaction(Transaction transaction)
```
- **Operation**: `INSERT INTO transactions`
- **Frequency**: Very High (every user expense/income entry)
- **Impact**: Updates account balance
- **Post-operation**: Calls `_updateAccountBalance()`

#### Query Transactions
```dart
getTransactions({limit, offset, accountId, category, startDate, endDate})
```
- **Operation**: `SELECT FROM transactions WHERE ... ORDER BY timestamp DESC`
- **Frequency**: Very High (main view, filtering)
- **Supports**: Pagination, filtering by account, category, date range

#### Update Transaction
```dart
updateTransaction(Transaction transaction)
```
- **Operation**: `UPDATE transactions WHERE id = ?`
- **Frequency**: Medium
- **Impact**: Updates account balance

#### Delete Transaction
```dart
deleteTransaction(String id)
```
- **Operation**: `DELETE FROM transactions WHERE id = ?`
- **Frequency**: Medium
- **Impact**: Updates account balance

---

### 2. **Account Balance Operations** (HIGH FREQUENCY)

#### Update Account Balance (Internal)
```dart
_updateAccountBalance(String accountId)
```
- **Operation**: Complex calculation
  ```sql
  SELECT SUM(CASE WHEN is_debit = 0 THEN converted_amount ELSE 0 END) as total_income,
         SUM(CASE WHEN is_debit = 1 THEN converted_amount ELSE 0 END) as total_expense
  FROM transactions WHERE account_id = ?
  ```
- **Formula**: `balance = initial_balance + total_income - total_expense`
- **Frequency**: Very High (triggered after every transaction change)
- **Critical**: Core calculation for account health

#### Get All Accounts
```dart
getAccounts()
```
- **Operation**: `SELECT FROM accounts WHERE is_active = 1 ORDER BY created_at DESC`
- **Frequency**: Very High (dashboard, transaction forms)

#### Set Account Balance
```dart
setAccountBalance(accountId, balance)
setAccountBalanceByName(accountName, balance)
setAccountBalanceFromCSV(accountName, csvBalance)
```
- **Operation**: `UPDATE accounts SET balance = ?, initial_balance = ? WHERE id = ?`
- **Frequency**: Medium (CSV imports, manual adjustments)

---

### 3. **Analytics & Reporting** (MEDIUM-HIGH FREQUENCY)

#### Get Net Worth
```dart
getNetWorth()
```
- **Operation**:
  ```sql
  SELECT SUM(CASE WHEN is_debt = 0 THEN balance ELSE -balance END) as net_worth
  FROM accounts WHERE is_active = 1
  ```
- **Frequency**: High (dashboard, reports)

#### Get Monthly Data
```dart
getMonthlyData(DateTime month)
```
- **Operation**:
  ```sql
  SELECT SUM(CASE WHEN is_debit = 0 THEN converted_amount ELSE 0 END) as total_income,
         SUM(CASE WHEN is_debit = 1 THEN converted_amount ELSE 0 END) as total_expense
  FROM transactions WHERE timestamp >= ? AND timestamp <= ?
  ```
- **Frequency**: High (charts, monthly reports)

#### Get Category Spending
```dart
getCategorySpending(category, startDate, endDate)
```
- **Operation**:
  ```sql
  SELECT SUM(converted_amount) as total
  FROM transactions WHERE category = ? AND is_debit = 1
    AND timestamp >= ? AND timestamp <= ?
  ```
- **Frequency**: High (budget tracking, category analysis)

---

### 4. **Budget Operations** (MEDIUM FREQUENCY)

#### Get Budgets
```dart
getBudgets()
```
- **Operation**: `SELECT FROM budgets`
- **Frequency**: Medium (budget tab, home widgets)

#### Insert/Update/Delete Budget
```dart
insertBudget(Budget budget)
updateBudget(Budget budget)
deleteBudget(String id)
```
- **Frequency**: Low-Medium (user budget management)

---

### 5. **Gamification Operations** (MEDIUM FREQUENCY)

#### Get/Update User Points
```dart
getUserPoints(userId)
updateUserPoints(UserPoints points)
addPoints(userId, points)
```
- **Frequency**: Medium (achievements, challenges)

#### Unlock Achievement
```dart
unlockAchievement(Achievement achievement)
```
- **Operation**: `INSERT INTO achievements` + `addPoints()`
- **Frequency**: Low-Medium (milestone events)

#### Get/Update Challenges
```dart
getChallenges()
updateChallenge(Challenge challenge)
completeChallenge(Challenge challenge, userId)
```
- **Frequency**: Low-Medium (gamification features)

---

### 6. **Net Worth Tracking** (MEDIUM FREQUENCY)

#### Record Net Worth Snapshot
```dart
recordNetWorthSnapshot()
```
- **Operation**: 
  - Calculates total balance across all accounts
  - `INSERT` or `UPDATE` daily snapshot
  - Checks for existing snapshot for today
- **Frequency**: Medium (daily automated, manual triggers)

#### Get Net Worth Snapshots
```dart
getNetWorthSnapshots({startDate, endDate})
```
- **Operation**: `SELECT FROM net_worth_snapshots WHERE date >= ? AND date <= ? ORDER BY date ASC`
- **Frequency**: Medium (net worth charts)

#### Get Net Worth Statistics
```dart
getNetWorthStatistics()
```
- **Complex Operation**: Calculates:
  - Current net worth
  - All-time high
  - Monthly growth
  - Yearly growth
  - Average monthly growth
- **Frequency**: Medium (statistics dashboard)

#### Generate Historical Snapshots
```dart
generateHistoricalSnapshots()
```
- **Operation**: One-time migration to create historical data
- **Complexity**: Very High (loops through all dates, recalculates balances)
- **Frequency**: Very Low (one-time or manual trigger)

---

### 7. **Income Analysis** (LOW-MEDIUM FREQUENCY)

#### Get Income by Source
```dart
getIncomeBySource({startDate, endDate})
```
- **Operation**:
  ```sql
  SELECT income_source, SUM(converted_amount) as total
  FROM transactions WHERE is_debit = 0
  GROUP BY income_source
  ```
- **Frequency**: Low-Medium (income analysis tab)

---

### 8. **Data Maintenance** (LOW FREQUENCY)

#### Cleanup Database
```dart
cleanupDatabase()
removeDuplicateAccounts()
```
- **Operations**: Multiple complex queries
- **Frequency**: Low (maintenance, data integrity fixes)

#### Clear Sample Data
```dart
clearSampleDataIfPresent()
```
- **Frequency**: Low (before CSV import)

---

## Database Operation Complexity Analysis

### Simple Operations (O(1) or O(log n))
- Single row inserts/updates
- Primary key lookups
- Account queries with indexes

### Medium Operations (O(n))
- Transaction queries with filters
- Category spending calculations
- Monthly data aggregations

### Complex Operations (O(n²) or higher)
- `_updateAccountBalance()` - aggregates all transactions per account
- `generateHistoricalSnapshots()` - loops through dates × accounts × transactions
- `cleanupDatabase()` - multiple nested queries

---

## Performance Optimizations

### Indexes
1. **transactions.timestamp** (DESC) - For chronological queries
2. **transactions.account_id** - For account-specific queries
3. **transactions.category** - For category filtering
4. **net_worth_snapshots.date** (DESC) - For time-series queries

### Computed Fields
- Account balance (computed from transactions, cached in accounts table)
- Net worth (computed from account balances)

### Denormalization
- `converted_amount` stored alongside `amount` and `original_currency`
- `balance` cached in accounts (avoids recalculation on every read)

---

## Data Integrity Measures

### Foreign Keys
- `accounts.currency_code` → `currencies.code`
- `transactions.account_id` → `accounts.id`
- `transactions.original_currency` → `currencies.code`

### Cascading Updates
- Transaction changes trigger `_updateAccountBalance()`
- Achievement unlocks trigger `addPoints()`
- Challenge completion triggers point rewards

### Soft Deletes
- Accounts use `is_active` flag (not actual deletion)
- Preserves transaction history

---

## Transaction Flow

```plantuml
@startuml Transaction_Flow

actor User
participant "UI Layer" as UI
participant "DatabaseService" as DB
database "SQLite" as SQL

User -> UI: Add Transaction
UI -> DB: insertTransaction(transaction)
DB -> SQL: INSERT INTO transactions
SQL --> DB: Success
DB -> DB: _updateAccountBalance(accountId)
DB -> SQL: SELECT SUM... FROM transactions
SQL --> DB: totals
DB -> SQL: UPDATE accounts SET balance
SQL --> DB: Success
DB --> UI: Transaction ID
UI --> User: Success Message

@enduml
```

---

## Key Findings

### Most Frequent Operations (Ranked)
1. **Transaction Queries** - Primary app functionality
2. **Account Balance Updates** - After every transaction
3. **Account List Retrieval** - Dashboard, forms
4. **Net Worth Calculations** - Dashboard widgets
5. **Monthly Analytics** - Charts and reports
6. **Category Spending** - Budget tracking
7. **Budget Queries** - Budget management
8. **Net Worth Snapshots** - Historical tracking
9. **Gamification Queries** - Points and achievements
10. **Income Analysis** - Income tracking

### Critical Performance Paths
1. Transaction insertion + balance update
2. Dashboard data loading (accounts + net worth + transactions)
3. Monthly chart generation
4. Historical snapshot generation (one-time, but very heavy)

### Bottlenecks
1. **Balance recalculation** on every transaction change (could be optimized with incremental updates) - **[See Optimization Strategy](BALANCE_OPTIMIZATION_STRATEGY.md)**
2. **Historical snapshot generation** - O(days × accounts × transactions)
3. **No explicit transaction batching** for bulk operations
4. **Frequent aggregate queries** without materialized views

### Recommendations
1. Consider implementing incremental balance updates (delta approach) - **[Detailed Strategy](BALANCE_OPTIMIZATION_STRATEGY.md)**
2. Add database connection pooling for concurrent operations
3. Implement caching layer for frequently accessed data (accounts, categories)
4. Add batch insert/update methods for CSV imports
5. Consider background jobs for heavy operations (historical snapshots)

---

## Database File Location
- **Development**: `${dbPath}/expense_tracker.db`
- **Version**: Stored in database metadata
- **Upgrades**: Handled via `onUpgrade` callback

---

*Generated: 2025-10-08*
*Database Version: 4*
*Analysis Tool: Manual code review + PlantUML*
