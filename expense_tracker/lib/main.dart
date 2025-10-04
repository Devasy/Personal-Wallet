import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'screens/home_screen.dart';
import 'screens/home_screen_riverpod.dart';
import 'screens/expense_screen.dart';
import 'screens/accounts_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/sms_settings_screen.dart';
import 'screens/sms_review_screen.dart';
import 'core/animations/animations.dart';
import 'services/haptic/haptic_service.dart';

void main() {
  runApp(
    // Wrap the app with ProviderScope for Riverpod
    const ProviderScope(child: PersonalWalletApp()),
  );
}

class PersonalWalletApp extends StatelessWidget {
  const PersonalWalletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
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
              '/home-riverpod': (context) =>
                  const HomeScreenRiverpod(), // New Riverpod screen for testing
            },
          );
        },
      );
  }
}

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ExpenseScreen(),
    const AccountsScreen(),
    const AnalyticsScreen(),
  ];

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
