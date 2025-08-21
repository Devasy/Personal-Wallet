## I want you to make a simple expense tracker app in flutter, with the following features:
1. Home Page
    - Overview of expenses ie. displaying net-worth in one card or just in top of page : "hey User, you're currently worth 12k$" and this text be bold and readable. 
    - A list of recent transactions with categories and amounts.
    - a line chart of rising cumilative expenses vs income for this month
2. Expense Page
    - all the transaction default sorted by most recent to oldest, search bar at the top.
    - A FAB to add expense include details like: [Desc, amount, category, for_whom, debit/credit toggle, account=default, time=current_default]
    - All transactions shall be editable by swiping left for delete and right for editing modal. Use appropriate animations here.
3. Accounts Page
    - You can add account here, and accounts have cards view with account name and their balance.
    - On clicking specific account's card we'll be presented with detailed view of that account: Top Half = line chart of that account's balance overtime, Lower half = recents transactions in that account.
    - For adding account use FAB, and as for starting balance. 
4. Search and Analytics page
    - TBD

## Genreal Notes:

- Now for storing data and respecting everyone's privacy We'll be storing data only locally in sql lite or whatever's best supported by flutter ecosystem.
- We be using a clean bottom navbar to display all this pages
- keep animations consistent, for example we are using a FAB then use same animations and all across all FAB's
- We will use google's material 3 design and support material you themeing.
- Use Appropriate haptics wherever need to make user experience more complete.


---
# Flutter Expense Tracker App - Complete Requirements

## Core Architecture
- **State Management**: Provider (simple and well-documented) or Riverpod (if you want more advanced features)
- **Database**: SQLite with sqflite plugin + backup/restore functionality
- **Architecture**: Repository pattern with service layer
- **Navigation**: Go Router for declarative routing
- **Theming**: Material 3 with dynamic color theming support

## Feature Specifications

### 1. Home Page (Dashboard)
**Net Worth Display:**
- Prominent card or header showing: "Hey [User], you're currently worth $12,000"
- Bold, readable typography (headlineSmall from Material 3)
- **Calculation**: All accounts (assets) - All debts - Future payables
- Color-coded: Green for positive, Red for negative, Gray for zero
- Animated counter effect when value changes
- Multi-currency support with conversion rates

**Recent Transactions:**
- List view showing last 10 transactions
- Each item displays: Icon (category), Description, Amount (colored), Date, Account
- Swipe-to-refresh functionality
- Tap to navigate to transaction details

**Monthly Chart:**
- Line chart showing cumulative expenses vs income for current month
- Two lines: Income (green), Expenses (red)
- Interactive with touch feedback and value display on tap
- Use fl_chart package for implementation

**Additional Elements:**
- Quick action buttons: "Add Expense", "Add Income"
- Monthly summary cards: Total Income, Total Expenses, Net Change

### 2. Expense/Transaction Page
**Transaction List:**
- Default sort: Most recent first
- Infinite scroll with pagination (50 items per page)
- Search bar with debounced input (300ms delay)
- Filter options: Date range, Category, Account, Type (Income/Expense)

**Add Transaction FAB:**
```dart
// Transaction Model
class Transaction {
  String id;
  String description;
  double amount;
  String category;
  String forWhom;          // Optional field
  bool isDebit;            // true = expense, false = income
  String accountId;
  DateTime timestamp;
  String? notes;           // Additional notes field
  String? receiptPath;     // For future receipt attachment
}
```

**Swipe Actions:**
- Swipe left: Delete with confirmation dialog + haptic feedback
- Swipe right: Edit modal with pre-filled data
- Smooth animations using AnimatedList and SlideTransition

**Form Validation:**
- Amount: Required, positive number with currency formatting
- Description: Required, max 100 characters
- Category: Required, hierarchical dropdown (Food > Groceries)
- Account: Default to primary account
- Currency: Auto-detect from account or manual selection
```dart
// Predefined Categories with Icons
final Map<String, List<CategoryItem>> predefinedCategories = {
  'Food': [
    CategoryItem('Groceries', Icons.local_grocery_store),
    CategoryItem('Restaurants', Icons.restaurant),
    CategoryItem('Fast Food', Icons.fastfood),
    CategoryItem('Coffee/Tea', Icons.local_cafe),
  ],
  'Transportation': [
    CategoryItem('Fuel', Icons.local_gas_station),
    CategoryItem('Public Transport', Icons.train),
    CategoryItem('Taxi/Rideshare', Icons.local_taxi),
    CategoryItem('Parking', Icons.local_parking),
    CategoryItem('Vehicle Maintenance', Icons.build),
  ],
  'Travel': [
    CategoryItem('Flights', Icons.flight),
    CategoryItem('Hotels', Icons.hotel),
    CategoryItem('Activities', Icons.attractions),
    CategoryItem('Travel Insurance', Icons.security),
  ],
  'Daily': [
    CategoryItem('Personal Care', Icons.face),
    CategoryItem('Clothing', Icons.checkroom),
    CategoryItem('Household Items', Icons.home),
    CategoryItem('Utilities', Icons.electrical_services),
  ],
  'Assets Expenses': [
    CategoryItem('Property Maintenance', Icons.home_repair_service),
    CategoryItem('Insurance', Icons.security),
    CategoryItem('Taxes', Icons.account_balance),
    CategoryItem('Investment Fees', Icons.trending_up),
  ],
  'Miscellaneous': [
    CategoryItem('Entertainment', Icons.movie),
    CategoryItem('Health/Medical', Icons.medical_services),
    CategoryItem('Education', Icons.school),
    CategoryItem('Gifts', Icons.card_giftcard),
    CategoryItem('Charity', Icons.volunteer_activism),
    CategoryItem('Other', Icons.category),
  ],
};
```

### 3. Accounts Page
**Account Cards View:**
- Grid layout (2 columns on phones, 3+ on tablets)
- Each card shows: Account name, Current balance, Account type icon
- Material 3 elevated cards with subtle shadows
- Color-coded balance (green/red/gray)

**Account Detail View:**
- **Top Half**: Interactive line chart showing balance over time (last 6 months)
- **Bottom Half**: Scrollable transaction list for this account only
- Floating action buttons: Edit Account, Add Transaction to Account
- Account statistics: Average monthly change, highest/lowest balance

**Add Account Features:**
- Account types: Checking, Savings, Credit Card, Cash, Investment
- Starting balance input with currency formatting
- Account color picker for visual identification
- Form validation and error handling

### 4. Search and Analytics Page
**Search Functionality:**
- Global search across all transactions
- **Visual Query Builder**: Drag-and-drop interface for complex queries
  - Filter blocks: Date Range, Amount Range, Category, Account, Type
  - Logical operators: AND, OR, NOT between filter blocks
  - Save and name custom query combinations
- Recent searches with quick access
- Query templates: "This Month's Food Expenses", "Large Transactions", etc.

**Analytics Dashboard:**
- **Spending by Category**: Pie chart with percentages
- **Monthly Trends**: Bar chart comparing month-over-month
- **Account Distribution**: Balance allocation across accounts
- **Top Expenses**: List of highest transactions this month
- **Spending Patterns**: Weekly/monthly averages
- **Income vs Expenses**: Comparative analysis with trends

**Export Features:**
- Export data as CSV
- Date range selection for exports
- Share functionality for reports

## Technical Implementation Details

### Database Schema
```sql
-- Currencies Table
CREATE TABLE currencies (
    code TEXT PRIMARY KEY,    -- USD, EUR, INR, etc.
    name TEXT NOT NULL,       -- US Dollar, Euro, Indian Rupee
    symbol TEXT NOT NULL,     -- $, €, ₹
    exchange_rate REAL NOT NULL DEFAULT 1.0,
    is_primary INTEGER NOT NULL DEFAULT 0
);

-- Accounts Table
CREATE TABLE accounts (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT NOT NULL,        -- checking, savings, credit_card, cash, investment, debt
    balance REAL NOT NULL DEFAULT 0,
    currency_code TEXT NOT NULL DEFAULT 'USD',
    color INTEGER NOT NULL,
    created_at INTEGER NOT NULL,
    is_active INTEGER NOT NULL DEFAULT 1,
    is_debt INTEGER NOT NULL DEFAULT 0,  -- for liability accounts
    FOREIGN KEY (currency_code) REFERENCES currencies (code)
);

-- Transactions Table
CREATE TABLE transactions (
    id TEXT PRIMARY KEY,
    account_id TEXT NOT NULL,
    description TEXT NOT NULL,
    amount REAL NOT NULL,
    original_currency TEXT NOT NULL,  -- currency when transaction was made
    converted_amount REAL NOT NULL,   -- amount in account's currency
    category TEXT NOT NULL,
    for_whom TEXT,
    is_debit INTEGER NOT NULL,
    timestamp INTEGER NOT NULL,
    notes TEXT,
    receipt_path TEXT,
    FOREIGN KEY (account_id) REFERENCES accounts (id),
    FOREIGN KEY (original_currency) REFERENCES currencies (code)
);

-- Categories Table (predefined + custom)
CREATE TABLE categories (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    parent_category TEXT,      -- Food, Transportation, etc.
    icon_name TEXT,
    is_custom INTEGER NOT NULL DEFAULT 0
);

-- Backup/Restore Metadata
CREATE TABLE backup_metadata (
    id INTEGER PRIMARY KEY,
    backup_date INTEGER NOT NULL,
    version TEXT NOT NULL,
    total_transactions INTEGER,
    total_accounts INTEGER
);
```

### Multi-Currency Support
```dart
class CurrencyService {
  // Primary currency conversion logic
  static double convertAmount(double amount, String fromCurrency, String toCurrency);
  
  // Popular currencies with auto-detection based on device locale
  static final List<Currency> supportedCurrencies = [
    Currency('USD', 'US Dollar', '\

### UI/UX Specifications

**Material 3 Components:**
- NavigationBar for bottom navigation
- FloatingActionButton.extended for primary actions
- FilledButton/OutlinedButton for secondary actions
- Material 3 color schemes with seed colors
- Proper elevation and shadows

**Animations:**
- Page transitions: Custom slide transitions
- List animations: Staggered animations for loading
- FAB animations: Scale and rotate on interaction
- Chart animations: Smooth data transitions
- Haptic feedback: Selection, impact, and success patterns

**Responsive Design:**
- Support for phones, tablets, and desktop
- Adaptive layouts using LayoutBuilder
- Breakpoint-based responsive design
- Proper keyboard handling and focus management

### Performance Optimizations
- Lazy loading for large transaction lists
- Image caching for receipt attachments
- Database indexing on frequently queried columns
- Widget rebuilding optimization with const constructors
- Memory management for chart data

### Accessibility Features
- Semantic labels for screen readers
- High contrast mode support
- Large text scaling support
- Voice-over navigation support
- Keyboard navigation where applicable

### Additional Features for Future Enhancement
- **Budgeting**: Set monthly budgets per category
- **Recurring Transactions**: Automatic expense/income entries
- **Receipt Scanner**: OCR for automatic transaction creation
- **Backup/Sync**: Optional cloud backup (respecting privacy)
- **Multi-currency**: Support for different currencies
- **Reports**: PDF generation for financial reports
- **Widgets**: Home screen widgets for quick expense entry

## Development Guidelines
- Use null safety throughout the application
- Implement proper error handling and user feedback
- Follow Flutter's official style guide
- Write unit tests for business logic
- Document public APIs and complex algorithms
- Use proper Git practices with conventional commits
- Implement CI/CD for automated testing and deployment

## Privacy & Security
- All data stored locally using encrypted SQLite
- No network requests for core functionality
- Optional analytics with user consent
- Secure storage for sensitive information
- Data export functionality for user control),
    Currency('EUR', 'Euro', '€'),
    Currency('GBP', 'British Pound', '£'),
    Currency('INR', 'Indian Rupee', '₹'),
    Currency('JPY', 'Japanese Yen', '¥'),
    Currency('CAD', 'Canadian Dollar', 'C\

### UI/UX Specifications

**Material 3 Components:**
- NavigationBar for bottom navigation
- FloatingActionButton.extended for primary actions
- FilledButton/OutlinedButton for secondary actions
- Material 3 color schemes with seed colors
- Proper elevation and shadows

**Animations:**
- Page transitions: Custom slide transitions
- List animations: Staggered animations for loading
- FAB animations: Scale and rotate on interaction
- Chart animations: Smooth data transitions
- Haptic feedback: Selection, impact, and success patterns

**Responsive Design:**
- Support for phones, tablets, and desktop
- Adaptive layouts using LayoutBuilder
- Breakpoint-based responsive design
- Proper keyboard handling and focus management

### Performance Optimizations
- Lazy loading for large transaction lists
- Image caching for receipt attachments
- Database indexing on frequently queried columns
- Widget rebuilding optimization with const constructors
- Memory management for chart data

### Accessibility Features
- Semantic labels for screen readers
- High contrast mode support
- Large text scaling support
- Voice-over navigation support
- Keyboard navigation where applicable

### Additional Features for Future Enhancement
- **Budgeting**: Set monthly budgets per category
- **Recurring Transactions**: Automatic expense/income entries
- **Receipt Scanner**: OCR for automatic transaction creation
- **Backup/Sync**: Optional cloud backup (respecting privacy)
- **Multi-currency**: Support for different currencies
- **Reports**: PDF generation for financial reports
- **Widgets**: Home screen widgets for quick expense entry

## Development Guidelines
- Use null safety throughout the application
- Implement proper error handling and user feedback
- Follow Flutter's official style guide
- Write unit tests for business logic
- Document public APIs and complex algorithms
- Use proper Git practices with conventional commits
- Implement CI/CD for automated testing and deployment

## Privacy & Security
- All data stored locally using encrypted SQLite
- No network requests for core functionality
- Optional analytics with user consent
- Secure storage for sensitive information
- Data export functionality for user control),
    Currency('AUD', 'Australian Dollar', 'A\

### UI/UX Specifications

**Material 3 Components:**
- NavigationBar for bottom navigation
- FloatingActionButton.extended for primary actions
- FilledButton/OutlinedButton for secondary actions
- Material 3 color schemes with seed colors
- Proper elevation and shadows

**Animations:**
- Page transitions: Custom slide transitions
- List animations: Staggered animations for loading
- FAB animations: Scale and rotate on interaction
- Chart animations: Smooth data transitions
- Haptic feedback: Selection, impact, and success patterns

**Responsive Design:**
- Support for phones, tablets, and desktop
- Adaptive layouts using LayoutBuilder
- Breakpoint-based responsive design
- Proper keyboard handling and focus management

### Performance Optimizations
- Lazy loading for large transaction lists
- Image caching for receipt attachments
- Database indexing on frequently queried columns
- Widget rebuilding optimization with const constructors
- Memory management for chart data

### Accessibility Features
- Semantic labels for screen readers
- High contrast mode support
- Large text scaling support
- Voice-over navigation support
- Keyboard navigation where applicable

### Additional Features for Future Enhancement
- **Budgeting**: Set monthly budgets per category
- **Recurring Transactions**: Automatic expense/income entries
- **Receipt Scanner**: OCR for automatic transaction creation
- **Backup/Sync**: Optional cloud backup (respecting privacy)
- **Multi-currency**: Support for different currencies
- **Reports**: PDF generation for financial reports
- **Widgets**: Home screen widgets for quick expense entry

## Development Guidelines
- Use null safety throughout the application
- Implement proper error handling and user feedback
- Follow Flutter's official style guide
- Write unit tests for business logic
- Document public APIs and complex algorithms
- Use proper Git practices with conventional commits
- Implement CI/CD for automated testing and deployment

## Privacy & Security
- All data stored locally using encrypted SQLite
- No network requests for core functionality
- Optional analytics with user consent
- Secure storage for sensitive information
- Data export functionality for user control),
    // ... more currencies
  ];
  
  // Manual exchange rate management (no external API dependency)
  static void updateExchangeRate(String currencyCode, double rate);
}
```

### Backup/Restore Functionality
```dart
class BackupService {
  // Export all data as encrypted JSON file
  Future<File> createBackup();
  
  // Import data from backup file with conflict resolution
  Future<void> restoreBackup(File backupFile, {bool mergeData = false});
  
  // Automatic local backups (weekly)
  void scheduleAutoBackup();
  
  // Backup validation and integrity check
  bool validateBackupFile(File backupFile);
}
```

### UI/UX Specifications

**Material 3 Components:**
- NavigationBar for bottom navigation
- FloatingActionButton.extended for primary actions
- FilledButton/OutlinedButton for secondary actions
- Material 3 color schemes with seed colors
- Proper elevation and shadows

**Animations:**
- Page transitions: Custom slide transitions
- List animations: Staggered animations for loading
- FAB animations: Scale and rotate on interaction
- Chart animations: Smooth data transitions
- Haptic feedback: Selection, impact, and success patterns

**Responsive Design:**
- Support for phones, tablets, and desktop
- Adaptive layouts using LayoutBuilder
- Breakpoint-based responsive design
- Proper keyboard handling and focus management

### Performance Optimizations
- Lazy loading for large transaction lists
- Image caching for receipt attachments
- Database indexing on frequently queried columns
- Widget rebuilding optimization with const constructors
- Memory management for chart data

### Accessibility Features
- Semantic labels for screen readers
- High contrast mode support
- Large text scaling support
- Voice-over navigation support
- Keyboard navigation where applicable

### Additional Features for Future Enhancement
- **Budgeting**: Set monthly budgets per category
- **Recurring Transactions**: Automatic expense/income entries
- **Receipt Scanner**: OCR for automatic transaction creation
- **Backup/Sync**: Optional cloud backup (respecting privacy)
- **Multi-currency**: Support for different currencies
- **Reports**: PDF generation for financial reports
- **Widgets**: Home screen widgets for quick expense entry

## Development Guidelines
- Use null safety throughout the application
- Implement proper error handling and user feedback
- Follow Flutter's official style guide
- Write unit tests for business logic
- Document public APIs and complex algorithms
- Use proper Git practices with conventional commits
- Implement CI/CD for automated testing and deployment

## Privacy & Security
- All data stored locally using encrypted SQLite
- No network requests for core functionality
- Optional analytics with user consent
- Secure storage for sensitive information
- Data export functionality for user control