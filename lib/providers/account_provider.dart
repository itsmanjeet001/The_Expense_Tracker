import 'package:flutter/material.dart';

/// Represents a user's account (cash, UPI, card, etc.)
class Account {
  final String id;
  final String name;
  final String type; // 'cash', 'upi', 'card', 'bank', etc.
  final String? currency; // Optional: INR, USD, EUR, etc.
  final bool isDefault;

  Account({
    required this.id,
    required this.name,
    required this.type,
    this.currency = 'INR',
    this.isDefault = false,
  });
}

/// Provider to manage multiple accounts
class AccountProvider with ChangeNotifier {
  List<Account> _accounts = [];

  AccountProvider() {
    _initializeDefaultAccounts();
  }

  void _initializeDefaultAccounts() {
    _accounts = [
      Account(
        id: 'acc_cash',
        name: 'Cash',
        type: 'cash',
        currency: 'INR',
        isDefault: true,
      ),
      Account(
        id: 'acc_upi',
        name: 'UPI',
        type: 'upi',
        currency: 'INR',
        isDefault: false,
      ),
      Account(
        id: 'acc_card',
        name: 'Debit Card',
        type: 'card',
        currency: 'INR',
        isDefault: false,
      ),
    ];
  }

  List<Account> get accounts => _accounts;

  void addAccount(Account account) {
    _accounts.add(account);
    notifyListeners();
    // TODO: Persist to Hive
  }

  void editAccount(Account account) {
    final index = _accounts.indexWhere((a) => a.id == account.id);
    if (index != -1) {
      _accounts[index] = account;
      notifyListeners();
      // TODO: Persist to Hive
    }
  }

  void deleteAccount(String id) {
    _accounts.removeWhere((a) => a.id == id);
    notifyListeners();
    // TODO: Persist to Hive
  }

  Account? getAccount(String id) => _accounts.firstWhere((a) => a.id == id, orElse: () => null as dynamic);
}
