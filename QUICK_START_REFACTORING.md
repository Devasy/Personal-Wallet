# Quick Start: Refactoring Implementation

This guide provides step-by-step instructions to begin refactoring your expense tracker app.

## 🚀 Step 1: Setup Riverpod (30 minutes)

### 1.1 Update pubspec.yaml

Add these dependencies:
```yaml
dependencies:
  # Replace provider with riverpod
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1
  
dev_dependencies:
  riverpod_generator: ^2.6.2
  build_runner: ^2.4.13
  riverpod_lint: ^2.6.2
  custom_lint: ^0.7.0
```

### 1.2 Run build

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### 1.3 Update main.dart

Replace the MultiProvider with ProviderScope:

**Before:**
```dart
void main() {
  runApp(const PersonalWalletApp());
}

class PersonalWalletApp extends StatelessWidget {
  const PersonalWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        // ... more providers
      ],
      child: MaterialApp(...),
    );
  }
}
```

**After:**
```dart
void main() {
  runApp(
    const ProviderScope(
      child: PersonalWalletApp(),
    ),
  );
}

class PersonalWalletApp extends ConsumerWidget {
  const PersonalWalletApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(...);
  }
}
```

---

## 🚀 Step 2: Create Base Widgets (1 hour)

### 2.1 Create Loading Indicator

Create `lib/core/presentation/widgets/loading_indicator.dart`:
```dart
import 'package:flutter/material.dart';

class LoadingIndicator extends StatelessWidget {
  final String? message;
  final double? size;

  const LoadingIndicator({
    super.key,
    this.message,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size ?? 40,
            height: size ?? 40,
            child: const CircularProgressIndicator(),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
```

### 2.2 Create Error State Widget

Create `lib/core/presentation/widgets/error_state_widget.dart`:
```dart
import 'package:flutter/material.dart';

class ErrorStateWidget extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;
  final String? message;

  const ErrorStateWidget({
    super.key,
    required this.error,
    this.onRetry,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              message ?? 'Something went wrong',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
```

### 2.3 Create Empty State Widget

Create `lib/core/presentation/widgets/empty_state_widget.dart`:
```dart
import 'package:flutter/material.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 80,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
```

### 2.4 Create AsyncValue Widget

Create `lib/core/presentation/widgets/async_value_widget.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'error_state_widget.dart';
import 'loading_indicator.dart';
import 'empty_state_widget.dart';

class AsyncValueWidget<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget Function(Object error, StackTrace stackTrace)? error;
  final Widget? loading;
  final bool Function(T data)? isEmpty;
  final Widget? empty;

  const AsyncValueWidget({
    super.key,
    required this.value,
    required this.data,
    this.error,
    this.loading,
    this.isEmpty,
    this.empty,
  });

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: (d) {
        // Check if data is empty and empty widget is provided
        if (isEmpty != null && isEmpty!(d) && empty != null) {
          return empty!;
        }
        return data(d);
      },
      error: (e, st) {
        if (error != null) {
          return error!(e, st);
        }
        return ErrorStateWidget(error: e);
      },
      loading: () => loading ?? const LoadingIndicator(),
    );
  }
}
```

---

## 🚀 Step 3: Create First Riverpod Provider (30 minutes)

### 3.1 Create Transaction Provider

Create `lib/core/providers/transaction_provider.dart`:
```dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/transaction.dart';
import '../services/database_service.dart';

part 'transaction_provider.g.dart';

@riverpod
class TransactionNotifier extends _$TransactionNotifier {
  DatabaseService get _db => DatabaseService();

  @override
  FutureOr<List<Transaction>> build() async {
    return await _fetchTransactions();
  }

  Future<List<Transaction>> _fetchTransactions() async {
    return await _db.getTransactions();
  }

  Future<void> addTransaction(Transaction transaction) async {
    // Set state to loading
    state = const AsyncValue.loading();
    
    // Perform the operation
    state = await AsyncValue.guard(() async {
      await _db.insertTransaction(transaction);
      return await _fetchTransactions();
    });
  }

  Future<void> updateTransaction(Transaction transaction) async {
    state = const AsyncValue.loading();
    
    state = await AsyncValue.guard(() async {
      await _db.updateTransaction(transaction);
      return await _fetchTransactions();
    });
  }

  Future<void> deleteTransaction(String id) async {
    state = const AsyncValue.loading();
    
    state = await AsyncValue.guard(() async {
      await _db.deleteTransaction(id);
      return await _fetchTransactions();
    });
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchTransactions());
  }
}

// Provider for recent transactions
@riverpod
Future<List<Transaction>> recentTransactions(RecentTransactionsRef ref) async {
  final db = DatabaseService();
  return await db.getTransactions(limit: 10);
}

// Provider for transactions filtered by account
@riverpod
Future<List<Transaction>> transactionsByAccount(
  TransactionsByAccountRef ref,
  String accountId,
) async {
  final db = DatabaseService();
  return await db.getTransactions(accountId: accountId);
}
```

### 3.2 Generate Provider Code

Run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate `transaction_provider.g.dart`.

### 3.3 Update a Screen to Use New Provider

Update `lib/screens/home_screen.dart`:

**Before:**
```dart
class HomeScreen extends StatefulWidget {
  // ... stateful logic
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer2<AccountProvider, TransactionProvider>(
      builder: (context, accountProvider, transactionProvider, child) {
        if (transactionProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        // ... rest of the code
      },
    );
  }
}
```

**After:**
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/transaction_provider.dart';
import '../core/presentation/widgets/async_value_widget.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionNotifierProvider);
    final recentTransactionsAsync = ref.watch(recentTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker')),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(transactionNotifierProvider.future),
        child: AsyncValueWidget(
          value: transactionsAsync,
          data: (transactions) {
            return ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                return TransactionListItem(
                  transaction: transactions[index],
                );
              },
            );
          },
          isEmpty: (transactions) => transactions.isEmpty,
          empty: EmptyStateWidget(
            icon: Icons.receipt_long,
            title: 'No transactions yet',
            subtitle: 'Add your first transaction to get started',
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add transaction
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

---

## 🚀 Step 4: Create Directory Structure (15 minutes)

Run these commands:

```bash
# Create app feature directories
mkdir -p lib/app/accounts/widgets
mkdir -p lib/app/transactions/widgets
mkdir -p lib/app/analytics/widgets
mkdir -p lib/app/settings/widgets
mkdir -p lib/app/home/widgets
mkdir -p lib/app/layout

# Create core directories
mkdir -p lib/core/presentation/widgets
mkdir -p lib/core/presentation/theme
mkdir -p lib/core/presentation/animations
mkdir -p lib/core/providers
mkdir -p lib/core/routes
mkdir -p lib/core/utils/extensions
mkdir -p lib/core/utils/helpers
mkdir -p lib/core/services/sms
mkdir -p lib/core/services/export
mkdir -p lib/core/database/migrations

# Create shared widgets directory
mkdir -p lib/shared/cards
mkdir -p lib/shared/buttons
mkdir -p lib/shared/dialogs
```

---

## 🚀 Step 5: Create Theme System (30 minutes)

### 5.1 Create App Colors

Create `lib/core/presentation/theme/app_colors.dart`:
```dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary colors
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color primaryLightGreen = Color(0xFF4CAF50);
  static const Color primaryDarkGreen = Color(0xFF1B5E20);

  // Transaction type colors
  static const Color incomeGreen = Color(0xFF4CAF50);
  static const Color expenseRed = Color(0xFFE53935);
  
  // Category colors
  static const List<Color> categoryColors = [
    Color(0xFF2196F3), // Blue
    Color(0xFF9C27B0), // Purple
    Color(0xFFFF9800), // Orange
    Color(0xFFE91E63), // Pink
    Color(0xFF00BCD4), // Cyan
    Color(0xFF8BC34A), // Light Green
    Color(0xFFFFEB3B), // Yellow
    Color(0xFF795548), // Brown
  ];

  // Semantic colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFE53935);
  static const Color info = Color(0xFF2196F3);
}
```

### 5.2 Create App Theme

Create `lib/core/presentation/theme/app_theme.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData getTheme({
    required Brightness brightness,
    ColorScheme? dynamicColorScheme,
  }) {
    final isDark = brightness == Brightness.dark;
    
    ColorScheme colorScheme;
    
    if (dynamicColorScheme != null) {
      // Use Material You dynamic colors
      colorScheme = dynamicColorScheme.harmonized();
    } else {
      // Fallback theme
      colorScheme = ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        brightness: brightness,
      );
    }

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: brightness,
      
      // App Bar
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      
      // Card
      cardTheme: CardTheme(
        elevation: isDark ? 1 : 2,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      
      // FAB
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      
      // List Tile
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
  
  static ThemeData getLightTheme(ColorScheme? dynamicColorScheme) {
    return getTheme(
      brightness: Brightness.light,
      dynamicColorScheme: dynamicColorScheme,
    );
  }
  
  static ThemeData getDarkTheme(ColorScheme? dynamicColorScheme) {
    return getTheme(
      brightness: Brightness.dark,
      dynamicColorScheme: dynamicColorScheme,
    );
  }
}
```

### 5.3 Update main.dart to Use Theme

```dart
import 'package:dynamic_color/dynamic_color.dart';
import 'core/presentation/theme/app_theme.dart';

class PersonalWalletApp extends ConsumerWidget {
  const PersonalWalletApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DynamicColorBuilder(
      builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
        return MaterialApp(
          title: 'Personal Wallet',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.getLightTheme(lightDynamic),
          darkTheme: AppTheme.getDarkTheme(darkDynamic),
          themeMode: ThemeMode.system,
          home: const MainScreen(),
        );
      },
    );
  }
}
```

---

## 🚀 Step 6: Create Helper Extensions (20 minutes)

### 6.1 Date Extensions

Create `lib/core/utils/extensions/date_extensions.dart`:
```dart
import 'package:intl/intl.dart';

extension DateTimeExtensions on DateTime {
  String toFormattedString() {
    return DateFormat('MMM dd, yyyy').format(this);
  }

  String toFormattedDateTime() {
    return DateFormat('MMM dd, yyyy hh:mm a').format(this);
  }

  String toTimeString() {
    return DateFormat('hh:mm a').format(this);
  }

  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }

  bool isToday() {
    final now = DateTime.now();
    return isSameDay(now);
  }

  bool isYesterday() {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return isSameDay(yesterday);
  }

  String toRelativeString() {
    if (isToday()) return 'Today';
    if (isYesterday()) return 'Yesterday';
    
    final now = DateTime.now();
    final difference = now.difference(this);
    
    if (difference.inDays < 7) {
      return DateFormat('EEEE').format(this); // Day name
    }
    
    return toFormattedString();
  }
}
```

### 6.2 Double Extensions (for currency)

Create `lib/core/utils/extensions/double_extensions.dart`:
```dart
import 'package:intl/intl.dart';

extension DoubleExtensions on double {
  String toCurrency({String symbol = '\$', int decimalDigits = 2}) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimalDigits,
    );
    return formatter.format(this);
  }

  String toCompactCurrency({String symbol = '\$'}) {
    final formatter = NumberFormat.compactCurrency(symbol: symbol);
    return formatter.format(this);
  }

  String toFormattedString({int decimalDigits = 2}) {
    return toStringAsFixed(decimalDigits);
  }
}
```

### 6.3 Context Extensions

Create `lib/core/utils/extensions/context_extensions.dart`:
```dart
import 'package:flutter/material.dart';

extension BuildContextExtensions on BuildContext {
  // Theme shortcuts
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => theme.textTheme;
  ColorScheme get colorScheme => theme.colorScheme;
  
  // Media query shortcuts
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;
  bool get isSmallScreen => screenWidth < 600;
  bool get isMediumScreen => screenWidth >= 600 && screenWidth < 1024;
  bool get isLargeScreen => screenWidth >= 1024;
  
  // Navigation shortcuts
  Future<T?> push<T>(Widget page) {
    return Navigator.of(this).push<T>(
      MaterialPageRoute(builder: (_) => page),
    );
  }
  
  void pop<T>([T? result]) {
    Navigator.of(this).pop(result);
  }
  
  // Snackbar shortcut
  void showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? colorScheme.error : null,
      ),
    );
  }
  
  // Dialog shortcut
  Future<T?> showAppDialog<T>({
    required Widget child,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: this,
      barrierDismissible: barrierDismissible,
      builder: (_) => child,
    );
  }
}
```

---

## 📋 Next Steps

After completing these initial steps:

1. **Test the changes** - Make sure app still works
2. **Convert remaining providers** - Account, Settings, Currency
3. **Move screens to feature folders** - Following new structure
4. **Remove duplicate widgets** - Consolidate enhanced versions
5. **Add more extensions** - As needed
6. **Implement proper routing** - GoRouter
7. **Write tests** - For new providers and widgets

---

## 🎯 Immediate Benefits

After completing just these 6 steps, you'll already see:

- ✅ Cleaner state management with Riverpod
- ✅ Reusable UI components for common patterns
- ✅ Consistent theme system
- ✅ Helpful extensions reducing boilerplate
- ✅ Better organized code structure
- ✅ Less code duplication

The app will be much easier to maintain and extend!
