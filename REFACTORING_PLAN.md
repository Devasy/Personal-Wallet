# Technical Debt Reduction & Refactoring Plan

## Current Issues Identified

### 1. **Architecture Mismatch**
- ❌ Currently using **Provider** pattern
- ✅ Should migrate to **Riverpod** architecture (as per requirements)
- 📁 Reference: Monekin uses proper service layer architecture

### 2. **Code Duplication (DRY Violations)**

#### Service Layer Issues:
- Multiple database service calls scattered across providers
- Repeated error handling patterns
- Duplicated loading state management
- Similar CRUD operations in multiple places

#### UI/Widget Issues:
- Two ExpenseScreen implementations (`expense_screen.dart` and `expense_screen_new.dart`)
- Repeated loading indicators, error states, and empty states
- Duplicated form validation logic
- Similar card layouts across multiple widgets

#### Provider Issues:
- Repeated pattern: `_isLoading`, `_error`, `_setLoading()`, `_setError()`
- Similar CRUD methods across all providers
- Repeated provider initialization in widgets

### 3. **File Organization Issues**

#### Current Structure Problems:
```
lib/
  ├── core/
  │   └── animations/          # Only animations, missing other core functionality
  ├── models/                   # Good ✓
  ├── providers/               # Should be replaced with Riverpod providers
  ├── screens/                 # Too many screens in flat structure
  ├── services/                # Good but needs reorganization
  ├── utils/                   # Minimal utilities
  └── widgets/                 # Many widgets, some duplicated
```

#### Should Be (Following Riverpod + Monekin pattern):
```
lib/
  ├── main.dart
  ├── app/
  │   ├── accounts/
  │   │   ├── account_list_screen.dart
  │   │   ├── account_detail_screen.dart
  │   │   ├── add_account_dialog.dart
  │   │   └── widgets/
  │   ├── transactions/
  │   │   ├── transaction_list_screen.dart
  │   │   ├── add_transaction_screen.dart
  │   │   ├── transaction_detail_screen.dart
  │   │   └── widgets/
  │   ├── analytics/
  │   │   ├── analytics_screen.dart
  │   │   └── widgets/
  │   ├── settings/
  │   │   ├── settings_screen.dart
  │   │   ├── sms_settings_screen.dart
  │   │   └── widgets/
  │   ├── home/
  │   │   ├── home_screen.dart
  │   │   └── widgets/
  │   └── layout/
  │       ├── main_screen.dart (bottom nav)
  │       └── widgets/
  ├── core/
  │   ├── database/
  │   │   ├── database_service.dart
  │   │   ├── migrations/
  │   │   └── connection/
  │   ├── presentation/
  │   │   ├── theme/
  │   │   │   ├── app_theme.dart
  │   │   │   ├── app_colors.dart
  │   │   │   └── text_styles.dart
  │   │   ├── widgets/         # Reusable core widgets
  │   │   │   ├── loading_indicator.dart
  │   │   │   ├── error_state.dart
  │   │   │   ├── empty_state.dart
  │   │   │   └── base_card.dart
  │   │   └── animations/
  │   ├── providers/           # Riverpod providers & notifiers
  │   │   ├── transaction_provider.dart
  │   │   ├── account_provider.dart
  │   │   ├── settings_provider.dart
  │   │   └── currency_provider.dart
  │   ├── routes/
  │   │   ├── app_router.dart
  │   │   └── route_names.dart
  │   ├── services/            # Business logic services
  │   │   ├── sms/
  │   │   │   ├── sms_service.dart
  │   │   │   ├── sms_parser_service.dart
  │   │   │   ├── sms_permission_service.dart
  │   │   │   └── sms_settings_service.dart
  │   │   ├── export/
  │   │   │   ├── csv_export_service.dart
  │   │   │   └── csv_import_service.dart
  │   │   ├── currency_service.dart
  │   │   └── transaction_actions_service.dart
  │   ├── utils/
  │   │   ├── logger.dart
  │   │   ├── constants.dart
  │   │   ├── extensions/
  │   │   │   ├── date_extensions.dart
  │   │   │   ├── string_extensions.dart
  │   │   │   └── color_extensions.dart
  │   │   └── helpers/
  │   │       ├── validation_helpers.dart
  │   │       └── format_helpers.dart
  │   └── models/              # Domain models
  │       ├── transaction.dart
  │       ├── account.dart
  │       ├── currency.dart
  │       ├── category.dart
  │       └── sms_message.dart
  └── shared/                  # Shared widgets used across features
      ├── cards/
      ├── buttons/
      └── dialogs/
```

---

## Refactoring Strategy (Phase-by-Phase)

### 📦 **Phase 1: Setup Riverpod Foundation**
**Priority:** HIGH  
**Estimated Time:** 2-3 hours

#### Tasks:
1. Add Riverpod dependencies
   ```yaml
   dependencies:
     flutter_riverpod: ^2.6.1
     riverpod_annotation: ^2.6.1
   
   dev_dependencies:
     riverpod_generator: ^2.6.2
     build_runner: ^2.4.13
     riverpod_lint: ^2.6.2
   ```

2. Create base Riverpod provider structure
   - Create `lib/core/providers/` directory
   - Implement base provider classes
   - Set up code generation

3. Wrap app with ProviderScope
   - Update `main.dart`
   - Remove MultiProvider setup

### 📦 **Phase 2: Reorganize File Structure**
**Priority:** HIGH  
**Estimated Time:** 3-4 hours

#### Tasks:
1. Create new directory structure
2. Move files to feature-based organization:
   - `lib/app/accounts/` - All account-related screens & widgets
   - `lib/app/transactions/` - All transaction-related screens & widgets
   - `lib/app/analytics/` - Analytics screen & widgets
   - `lib/app/settings/` - Settings screens & widgets
   - `lib/app/home/` - Home screen & widgets

3. Create `core/presentation/widgets/` for reusable components
4. Organize services into logical subdirectories

### 📦 **Phase 3: Extract Common Patterns (DRY)**
**Priority:** HIGH  
**Estimated Time:** 4-5 hours

#### Tasks:

#### 3.1 Create Base State Management Classes
```dart
// core/presentation/widgets/base_async_value_widget.dart
// Handle AsyncValue states (loading, error, data)

// core/presentation/widgets/base_screen.dart
// Common screen scaffold with loading & error handling
```

#### 3.2 Create Reusable UI Components
```dart
// core/presentation/widgets/loading_indicator.dart
// core/presentation/widgets/error_state_widget.dart
// core/presentation/widgets/empty_state_widget.dart
// core/presentation/widgets/base_card.dart
// core/presentation/widgets/base_dialog.dart
```

#### 3.3 Extract Common Form Patterns
```dart
// core/presentation/widgets/forms/
//   ├── base_text_field.dart
//   ├── amount_input_field.dart
//   ├── category_selector.dart
//   └── account_selector.dart
```

#### 3.4 Consolidate Database Operations
- Create generic CRUD repository pattern
- Extract common query builders
- Unified error handling

#### 3.5 Provider State Management Pattern
```dart
// Instead of repeated _isLoading, _error patterns
// Use Riverpod's AsyncValue<T> built-in states
@riverpod
class TransactionNotifier extends _$TransactionNotifier {
  @override
  FutureOr<List<Transaction>> build() async {
    return await _fetchTransactions();
  }
  
  // Auto-handles loading/error states
}
```

### 📦 **Phase 4: Migrate Providers to Riverpod**
**Priority:** MEDIUM  
**Estimated Time:** 5-6 hours

#### Tasks:
1. Convert `TransactionProvider` → `TransactionNotifier`
2. Convert `AccountProvider` → `AccountNotifier`
3. Convert `SettingsProvider` → `SettingsNotifier`
4. Convert `CurrencyProvider` → `CurrencyNotifier`

5. Update all Consumer widgets to Riverpod's:
   - `Consumer` → `ConsumerWidget`
   - `Provider.of` → `ref.watch` or `ref.read`

### 📦 **Phase 5: Clean Up Duplicates**
**Priority:** MEDIUM  
**Estimated Time:** 2-3 hours

#### Tasks:
1. **Remove duplicate screens:**
   - Delete `expense_screen.dart` OR `expense_screen_new.dart` (keep better one)
   
2. **Consolidate similar widgets:**
   - `transaction_list_item.dart` vs `enhanced_transaction_list_item.dart`
   - `transaction_summary_card.dart` vs `enhanced_transaction_summary_card.dart`
   - `empty_transaction_state.dart` vs `enhanced_empty_transaction_state.dart`
   - Keep enhanced versions, delete old ones

3. **Extract common list patterns:**
   - Create `base_list_view.dart` with pull-to-refresh
   - Create `base_list_item.dart` with swipe actions

### 📦 **Phase 6: Create Theme System**
**Priority:** MEDIUM  
**Estimated Time:** 2-3 hours

#### Tasks:
1. Create `core/presentation/theme/` directory
2. Extract theme logic from `main.dart`:
   ```dart
   // core/presentation/theme/app_theme.dart
   // core/presentation/theme/app_colors.dart
   // core/presentation/theme/text_styles.dart
   ```
3. Create theme provider (Riverpod)
4. Support light/dark/system modes properly

### 📦 **Phase 7: Implement Proper Routing**
**Priority:** LOW  
**Estimated Time:** 2-3 hours

#### Tasks:
1. Move from named routes to GoRouter
2. Create `core/routes/app_router.dart`
3. Type-safe route definitions
4. Deep linking support

### 📦 **Phase 8: Add Extensions & Helpers**
**Priority:** LOW  
**Estimated Time:** 2-3 hours

#### Tasks:
1. Create useful extensions:
   ```dart
   // core/utils/extensions/date_extensions.dart
   // core/utils/extensions/string_extensions.dart
   // core/utils/extensions/double_extensions.dart (currency formatting)
   // core/utils/extensions/context_extensions.dart
   ```

2. Extract helper functions:
   ```dart
   // core/utils/helpers/validation_helpers.dart
   // core/utils/helpers/format_helpers.dart
   // core/utils/helpers/date_helpers.dart
   ```

### 📦 **Phase 9: Improve Service Layer**
**Priority:** MEDIUM  
**Estimated Time:** 3-4 hours

#### Tasks:
1. Create service interfaces/abstract classes
2. Implement dependency injection with Riverpod
3. Add proper error handling with custom exceptions
4. Create result/either types for error handling
5. Add logging throughout services

### 📦 **Phase 10: Testing & Documentation**
**Priority:** LOW  
**Estimated Time:** Ongoing

#### Tasks:
1. Add unit tests for providers
2. Add widget tests for reusable components
3. Document code with proper comments
4. Create ARCHITECTURE.md documentation
5. Update README.md

---

## Key DRY Violations to Fix

### 1. **Loading State Pattern** (Repeated in ALL providers)
**Before:**
```dart
bool _isLoading = false;
bool get isLoading => _isLoading;

void _setLoading(bool value) {
  _isLoading = value;
  notifyListeners();
}
```

**After (Riverpod):**
```dart
@riverpod
class TransactionNotifier extends _$TransactionNotifier {
  @override
  FutureOr<List<Transaction>> build() async {
    // AsyncValue automatically handles loading state
    return await _fetchTransactions();
  }
}

// In UI: ref.watch(transactionNotifierProvider).when(
//   loading: () => LoadingIndicator(),
//   error: (e, st) => ErrorState(e),
//   data: (data) => ListView(...),
// )
```

### 2. **Error Handling** (Repeated everywhere)
**Before:**
```dart
String? _error;
String? get error => _error;

void _setError(String? value) {
  _error = value;
  notifyListeners();
}

// In every method:
try {
  // ... code
} catch (e) {
  _setError('Failed to ...: $e');
}
```

**After:**
```dart
// Create sealed result type
sealed class Result<T> {
  const Result();
}

class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

class Failure<T> extends Result<T> {
  final String message;
  final Exception? exception;
  const Failure(this.message, [this.exception]);
}

// Use in services
Future<Result<List<Transaction>>> getTransactions() async {
  try {
    final data = await _database.query(...);
    return Success(data);
  } catch (e) {
    return Failure('Failed to load transactions', e);
  }
}
```

### 3. **Database Queries** (Similar patterns repeated)
**Before:**
```dart
// Repeated in multiple methods
final db = await database;
final List<Map<String, dynamic>> maps = await db.query(
  'transactions',
  where: '...',
  orderBy: 'timestamp DESC',
);
return List.generate(maps.length, (i) => Transaction.fromMap(maps[i]));
```

**After:**
```dart
// Create generic repository
class Repository<T> {
  final String tableName;
  final T Function(Map<String, dynamic>) fromMap;
  
  Future<List<T>> getAll({String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    final maps = await db.query(tableName, where: where, whereArgs: whereArgs);
    return maps.map(fromMap).toList();
  }
}

// Usage
final transactionRepo = Repository<Transaction>(
  tableName: 'transactions',
  fromMap: Transaction.fromMap,
);
```

### 4. **Form Validation** (Repeated in multiple screens)
**Before:**
```dart
// Repeated in each form screen
String? _validateAmount(String? value) {
  if (value == null || value.isEmpty) {
    return 'Please enter an amount';
  }
  final amount = double.tryParse(value);
  if (amount == null || amount <= 0) {
    return 'Please enter a valid amount';
  }
  return null;
}
```

**After:**
```dart
// core/utils/helpers/validation_helpers.dart
class Validators {
  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.isEmpty) {
      return '$field is required';
    }
    return null;
  }
  
  static String? amount(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an amount';
    }
    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return 'Please enter a valid amount';
    }
    return null;
  }
  
  static String? compose(List<String? Function(String?)> validators) {
    return (String? value) {
      for (final validator in validators) {
        final result = validator(value);
        if (result != null) return result;
      }
      return null;
    };
  }
}
```

### 5. **Empty/Loading/Error States** (Repeated in every list view)
**Before:**
```dart
// Repeated in multiple screens
if (isLoading) {
  return const Center(child: CircularProgressIndicator());
}

if (error != null) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error, size: 64, color: Colors.red),
        const SizedBox(height: 16),
        Text(error!),
        ElevatedButton(onPressed: _retry, child: const Text('Retry')),
      ],
    ),
  );
}

if (items.isEmpty) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.inbox, size: 64),
        Text('No items found'),
      ],
    ),
  );
}
```

**After:**
```dart
// core/presentation/widgets/async_value_widget.dart
class AsyncValueWidget<T> extends StatelessWidget {
  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final Widget Function(Object error, StackTrace stackTrace)? error;
  final Widget? loading;

  Widget build(BuildContext context) {
    return value.when(
      data: data,
      error: error ?? (e, st) => ErrorStateWidget(error: e, onRetry: ...),
      loading: () => loading ?? const LoadingIndicator(),
    );
  }
}

// Usage in screens becomes one line:
AsyncValueWidget(
  value: ref.watch(transactionsProvider),
  data: (transactions) => TransactionList(transactions),
)
```

---

## Benefits After Refactoring

### ✅ **Code Quality**
- Reduced code duplication by ~40%
- Better separation of concerns
- Easier to test
- Type-safe state management

### ✅ **Maintainability**
- Clear feature-based structure
- Easy to locate files
- Consistent patterns throughout app
- Self-documenting code organization

### ✅ **Developer Experience**
- Faster feature development
- Less boilerplate code
- Better auto-completion
- Easier onboarding for new developers

### ✅ **Performance**
- Better state management with Riverpod
- Automatic disposal of resources
- Optimized rebuilds
- Better caching strategies

---

## Migration Checklist

- [ ] Phase 1: Setup Riverpod Foundation
- [ ] Phase 2: Reorganize File Structure  
- [ ] Phase 3: Extract Common Patterns
- [ ] Phase 4: Migrate Providers to Riverpod
- [ ] Phase 5: Clean Up Duplicates
- [ ] Phase 6: Create Theme System
- [ ] Phase 7: Implement Proper Routing
- [ ] Phase 8: Add Extensions & Helpers
- [ ] Phase 9: Improve Service Layer
- [ ] Phase 10: Testing & Documentation

---

## Notes

- Start with Phase 1-3 as they provide the foundation
- Phases can be done incrementally without breaking the app
- Each phase should be tested before moving to the next
- Keep the old code until new implementation is verified
- Use feature flags if needed for gradual rollout

---

## References

- [Riverpod Documentation](https://riverpod.dev/)
- [Riverpod Architecture Guide](https://codewithandrea.com/articles/flutter-app-architecture-riverpod-introduction/)
- Monekin App Structure (in references folder)
- [DRY Principle](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself)
