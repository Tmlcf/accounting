import 'package:flutter/material.dart';
import 'screens/login_page.dart';
import 'screens/main_navigation.dart';
import 'screens/add_transaction_page.dart';

void main() {
  runApp(const AccountingApp());
}

// A global notifier to handle theme changes dynamically
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

class AccountingApp extends StatelessWidget {
  const AccountingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Premium Accounting App',
          debugShowCheckedModeBanner: false,

          themeMode: currentMode,

          // Light Theme
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6366F1),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF9FAFB),
            cardTheme: const CardThemeData(
              color: Colors.white,
              elevation: 2,
              margin: EdgeInsets.symmetric(vertical: 8),
            ),
          ),

          // Dark Theme
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF818CF8),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            cardTheme: const CardThemeData(
              color: Color(0xFF1E293B),
              elevation: 2,
              margin: EdgeInsets.symmetric(vertical: 8),
            ),
          ),

          // หน้าเริ่มต้น
          initialRoute: '/login',

          routes: {
            '/login': (context) => const LoginPage(),
            '/main': (context) => const MainNavigation(),
            // Add Transaction (no arguments = create mode)
            '/add_transaction': (context) => const AddTransactionPage(),
          },

          // onGenerateRoute handles routes that need arguments (e.g. edit mode)
          onGenerateRoute: (settings) {
            if (settings.name == '/edit_transaction') {
              return MaterialPageRoute(
                builder: (context) => AddTransactionPage(
                  transaction: settings.arguments as dynamic,
                ),
                settings: settings,
              );
            }
            return null;
          },
        );
      },
    );
  }
}
