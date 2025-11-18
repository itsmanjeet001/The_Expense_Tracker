import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SettingsProvider extends ChangeNotifier {
  // Theme settings
  ThemeMode _themeMode = ThemeMode.light;
  
  // Currency settings
  String _currencyCode = 'USD';
  String _currencySymbol = '\$';
  String _currencyLocale = 'en_US';

  // Notification settings
  bool _allNotifications = true;
  bool _transactionAlerts = true;
  bool _budgetAlerts = true;

  // Getters
  ThemeMode get themeMode => _themeMode;
  String get currencyCode => _currencyCode;
  String get currencySymbol => _currencySymbol;
  String get currencyLocale => _currencyLocale;
  bool get allNotifications => _allNotifications;
  bool get transactionAlerts => _transactionAlerts;
  bool get budgetAlerts => _budgetAlerts;

  // Get currency formatter
  NumberFormat getCurrencyFormatter() {
    return NumberFormat.currency(
      locale: _currencyLocale,
      symbol: _currencySymbol,
      decimalDigits: 2,
    );
  }

  // Theme Methods
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setLightMode() {
    setThemeMode(ThemeMode.light);
  }

  void setDarkMode() {
    setThemeMode(ThemeMode.dark);
  }

  void setSystemDefault() {
    setThemeMode(ThemeMode.system);
  }

  // Currency Methods
  void setCurrency({
    required String code,
    required String symbol,
    required String locale,
  }) {
    _currencyCode = code;
    _currencySymbol = symbol;
    _currencyLocale = locale;
    notifyListeners();
  }

  void setUSD() {
    setCurrency(
      code: 'USD',
      symbol: '\$',
      locale: 'en_US',
    );
  }

  void setEUR() {
    setCurrency(
      code: 'EUR',
      symbol: '€',
      locale: 'de_DE',
    );
  }

  void setGBP() {
    setCurrency(
      code: 'GBP',
      symbol: '£',
      locale: 'en_GB',
    );
  }

  void setINR() {
    setCurrency(
      code: 'INR',
      symbol: '₹',
      locale: 'en_IN',
    );
  }

  // Notification Methods
  void toggleAllNotifications() {
    _allNotifications = !_allNotifications;
    notifyListeners();
  }

  void toggleTransactionAlerts() {
    _transactionAlerts = !_transactionAlerts;
    notifyListeners();
  }

  void toggleBudgetAlerts() {
    _budgetAlerts = !_budgetAlerts;
    notifyListeners();
  }

  void setAllNotifications(bool value) {
    _allNotifications = value;
    notifyListeners();
  }
}
