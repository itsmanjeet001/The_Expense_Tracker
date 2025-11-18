import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/login_screen.dart';
import 'screens/main_app_shell.dart';

void main() {
  // In a complete app, Hive/sqflite initialization would go here.
  runApp(const FinanceTrackerApp());
}

class FinanceTrackerApp extends StatelessWidget {
  const FinanceTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Provider setup for state management
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => TransactionProvider()),
  ChangeNotifierProvider(create: (context) => SettingsProvider()),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, child) => MaterialApp(
          title: 'Personal Finance Tracker',
          theme: ThemeData(
          // Clean typography and color scheme
          primarySwatch: Colors.deepPurple,
          scaffoldBackgroundColor: Colors.grey.shade50,
          appBarTheme: const AppBarTheme(
            elevation: 0,
            backgroundColor: Colors.transparent,
            titleTextStyle: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          useMaterial3: true,
        ),
        // Apply selected theme mode from settings
        themeMode: settings.themeMode,
        darkTheme: ThemeData.dark(),
          home: const AuthWrapper(),
          routes: {
            '/home': (context) => const MainAppShell(),
            '/login': (context) => const LoginScreen(),
          },
        ),
      ),
    );
  }
}

/// Wrapper to decide between login and main app based on auth state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isAuthenticated) {
          return const MainAppShell();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}