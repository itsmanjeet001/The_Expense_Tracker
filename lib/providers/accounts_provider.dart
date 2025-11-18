import 'package:flutter/material.dart';
import '../models/account.dart';
// transaction_provider unused here; balances are calculated from passed transactions

class AccountsProvider extends ChangeNotifier {
  List<Account> _accounts = List<Account>.from(mockAccounts);
  String? _activeAccountId;

  AccountsProvider() {
    if (_accounts.isNotEmpty) _activeAccountId = _accounts.first.id;
  }

  List<Account> get accounts => _accounts;
  Account? get activeAccount {
    try {
      return _accounts.firstWhere((a) => a.id == _activeAccountId);
    } catch (e) {
      return _accounts.isNotEmpty ? _accounts.first : null;
    }
  }

  void addAccount(Account account) {
    _accounts.add(account);
    notifyListeners();
  }

  void removeAccount(String id) {
    _accounts.removeWhere((a) => a.id == id);
    if (_activeAccountId == id) _activeAccountId = _accounts.isNotEmpty ? _accounts.first.id : null;
    notifyListeners();
  }

  void setActiveAccount(String id) {
    _activeAccountId = id;
    notifyListeners();
  }

  void renameAccount(String id, String newName) {
    final idx = _accounts.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _accounts[idx] = Account(name: newName, type: _accounts[idx].type, currency: _accounts[idx].currency, color: _accounts[idx].color);
      notifyListeners();
    }
  }

  // Compute balance for an account by inspecting transactions
  double balanceFor(String accountId, List transactions) {
    double total = 0.0;
    for (final tx in transactions) {
      if (tx.accountId == accountId) {
        if (tx.type.toString().contains('income')) {
          total += tx.amount;
        } else {
          total -= tx.amount;
        }
      }
    }
    return total;
  }
}
