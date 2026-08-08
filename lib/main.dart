import 'package:flutter/material.dart';
import 'screens/login_page.dart';
import 'screens/main_navigation.dart';

void main() {
  runApp(const MyApp());
}

// A global notifier to handle theme changes dynamically
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'Premium Accounting App',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF6366F1), // Indigo
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF9FAFB),
            cardTheme: const CardThemeData(
              color: Colors.white,
              elevation: 2,
              margin: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF818CF8), // Light Indigo for Dark Mode
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF0F172A), // Slate 900
            cardTheme: const CardThemeData(
              color: Color(0xFF1E293B), // Slate 800
              elevation: 2,
              margin: EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          initialRoute: '/login',
          routes: {
            '/login': (context) => const LoginPage(),
            '/main': (context) => const MainNavigation(),
          },
        );
      },
    );
  }
}
