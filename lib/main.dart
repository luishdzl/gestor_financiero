import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'theme/app_theme.dart';
import 'providers/app_provider.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/categories/income_categories_screen.dart';
import 'screens/categories/expense_categories_screen.dart';
import 'screens/transactions/transactions_screen.dart';
import 'screens/reports/reports_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'providers/reports_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (Platform.isLinux || Platform.isMacOS || Platform.isWindows) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ThemeProvider()..init(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => AppProvider()..init()),
              ChangeNotifierProvider(create: (_) => ReportsProvider()),
            ],
            child: MaterialApp(
              title: 'Gestor Financiero',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeProvider.themeMode,
              home: const MainShell(),
            ),
          );
        },
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  void _goToTransactions() => setState(() => _selectedIndex = 3);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardScreen(onViewAllTransactions: _goToTransactions),
          const IncomeCategoriesScreen(),
          const ExpenseCategoriesScreen(),
          const TransactionsScreen(),
          const ReportsScreen(),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined, color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.home, color: colorScheme.primary),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up_outlined, color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.trending_up, color: colorScheme.primary),
            label: 'Ingresos',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_down_outlined, color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.trending_down, color: colorScheme.primary),
            label: 'Gastos',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined, color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.receipt_long, color: colorScheme.primary),
            label: 'Transacc.',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined, color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.bar_chart, color: colorScheme.primary),
            label: 'Reportes',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined, color: colorScheme.onSurface.withValues(alpha: 0.6)),
            selectedIcon: Icon(Icons.settings, color: colorScheme.primary),
            label: 'Config.',
          ),
        ],
      ),
    );
  }
}
