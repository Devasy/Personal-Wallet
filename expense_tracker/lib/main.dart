import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'providers/transaction_provider.dart';
import 'providers/account_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/currency_provider.dart';
import 'providers/budget_provider.dart';
import 'providers/gamification_provider.dart';
import 'providers/custom_options_provider.dart';
import 'screens/home_screen.dart';
import 'screens/expense_screen.dart';
import 'screens/accounts_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/sms_settings_screen.dart';
import 'screens/sms_review_screen.dart';
import 'screens/optimization_screen.dart';
import 'services/sms_service.dart';
import 'services/database_service.dart';
import 'core/animations/animations.dart';
import 'services/haptic/haptic_service.dart';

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
        ChangeNotifierProvider(create: (_) => AccountProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(
          create: (_) => CustomOptionsProvider(DatabaseService()),
        ),
        ChangeNotifierProvider(
          create: (_) => BudgetProvider(DatabaseService()),
        ),
        ChangeNotifierProvider(
          create: (_) => GamificationProvider(DatabaseService()),
        ),
        ChangeNotifierProxyProvider<SettingsProvider, CurrencyProvider>(
          create: (context) => CurrencyProvider(
            Provider.of<SettingsProvider>(context, listen: false),
          ),
          update: (context, settingsProvider, currencyProvider) =>
              currencyProvider ?? CurrencyProvider(settingsProvider),
        ),
      ],
      child: DynamicColorBuilder(
        builder: (ColorScheme? lightDynamic, ColorScheme? darkDynamic) {
          // Fallback colors if dynamic colors are not available
          ColorScheme lightColorScheme;
          ColorScheme darkColorScheme;

          if (lightDynamic != null && darkDynamic != null) {
            // Use dynamic colors from Material You
            lightColorScheme = lightDynamic.harmonized();
            darkColorScheme = darkDynamic.harmonized();
          } else {
            // Fallback to a wallet-themed green color
            lightColorScheme = ColorScheme.fromSeed(
              seedColor: const Color(
                0xFF2E7D32,
              ), // Green for money/wallet theme
              brightness: Brightness.light,
            );
            darkColorScheme = ColorScheme.fromSeed(
              seedColor: const Color(
                0xFF2E7D32,
              ), // Green for money/wallet theme
              brightness: Brightness.dark,
            );
          }

          return MaterialApp(
            title: 'Personal Wallet',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: lightColorScheme,
              cardTheme: const CardThemeData(
                elevation: 2,
                margin: EdgeInsets.all(8),
              ),
              floatingActionButtonTheme: const FloatingActionButtonThemeData(
                elevation: 4,
              ),
              appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: darkColorScheme,
              cardTheme: const CardThemeData(
                elevation: 2,
                margin: EdgeInsets.all(8),
              ),
              floatingActionButtonTheme: const FloatingActionButtonThemeData(
                elevation: 4,
              ),
              appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
            ),
            themeMode: ThemeMode.system,
            home: const MainScreen(),
            routes: {
              '/settings': (context) => const SettingsScreen(),
              '/sms-settings': (context) => const SmsSettingsScreen(),
              '/sms-review': (context) => const SmsReviewScreen(),
              '/optimization': (context) => const OptimizationScreen(),
            },
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ExpenseScreen(),
    const AccountsScreen(),
    const AnalyticsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Schedule the data loading after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
      _setupProviderCallbacks();
    });
  }

  void _setupProviderCallbacks() {
    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );
    final transactionProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );

    // Set up callback so transaction changes refresh account balances
    transactionProvider.onBalanceChanged = () {
      accountProvider.loadAccounts();
    };
  }

  Future<void> _loadInitialData() async {
    final accountProvider = Provider.of<AccountProvider>(
      context,
      listen: false,
    );
    final transactionProvider = Provider.of<TransactionProvider>(
      context,
      listen: false,
    );

    await accountProvider.loadAccounts();
    await transactionProvider.loadTransactions();

    // Auto-process SMS messages if enabled
    await _processAutoSmsTransactions(transactionProvider);
  }

  Future<void> _processAutoSmsTransactions(
    TransactionProvider transactionProvider,
  ) async {
    try {
      final accountProvider = Provider.of<AccountProvider>(
        context,
        listen: false,
      );

      // Get the first available account as default
      if (accountProvider.accounts.isEmpty) {
        return; // No accounts available, can't create transactions
      }

      final defaultAccount = accountProvider.accounts.first;
      final smsService = SmsService();
      final createdCount = await smsService.processNewSmsAndAutoCreate((
        transaction,
      ) async {
        // Use the default account ID for SMS transactions
        await transactionProvider.addTransaction(
          accountId: defaultAccount.id,
          description: transaction.description,
          amount: transaction.amount,
          category: transaction.category,
          forWhom: transaction.forWhom,
          isDebit: transaction.isDebit,
          notes: transaction.notes,
          timestamp: transaction.timestamp,
        );
      });

      if (createdCount > 0) {
        // Refresh transactions to show the new ones
        await transactionProvider.loadTransactions();

        // Show a subtle notification (optional)
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Added $createdCount transactions from SMS'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      // Silently fail to avoid disrupting app startup
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeIndexedStack(
        index: _currentIndex,
        children: _screens,
        duration: AppAnimations.pageTransition,
        curve: AppCurves.standard,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          if (index != _currentIndex) {
            HapticService.navigation();
            setState(() {
              _currentIndex = index;
            });
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Expenses',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Accounts',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
        ],
      ),
    );
  }
}
