import 'package:flutter/material.dart';
import '../models/transaction.dart';
import 'package:collection/collection.dart'; // Requires 'collection' package

class TransactionProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  // Filters
  String? _filterCategoryId;
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;
  // All data will come from user input only
  // No fake/mock transactions
  // 
  // NOTE: Hive/local persistence will be integrated here
  // For now, transactions are held in memory during the app session

  List<Transaction> get transactions => _transactions;

  /// Returns transactions after applying category/date filters (if set)
  List<Transaction> get filteredTransactions {
    return _transactions.where((tx) {
      if (_filterCategoryId != null && tx.category.id != _filterCategoryId) return false;
      if (_filterStartDate != null && tx.date.isBefore(_filterStartDate!)) return false;
      if (_filterEndDate != null && tx.date.isAfter(_filterEndDate!)) return false;
      return true;
    }).toList();
  }

  // Filter setters
  void setFilterCategory(String? categoryId) {
    _filterCategoryId = categoryId;
    notifyListeners();
  }

  String? get currentFilterCategoryId => _filterCategoryId;

  void setFilterDateRange(DateTime? start, DateTime? end) {
    _filterStartDate = start;
    _filterEndDate = end;
    notifyListeners();
  }

  void clearFilters() {
    _filterCategoryId = null;
    _filterStartDate = null;
    _filterEndDate = null;
    notifyListeners();
  }

  double get walletBalance {
    final income = _transactions.where((tx) => tx.type == TransactionType.income).map((tx) => tx.amount).sum;
    final expense = _transactions.where((tx) => tx.type == TransactionType.expense).map((tx) => tx.amount).sum;
    return income - expense;
  }

  // Gets expense for the current month
  double get currentMonthExpense {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return _transactions
        .where((tx) =>
    tx.type == TransactionType.expense &&
        tx.date.isAfter(startOfMonth))
        .map((tx) => tx.amount)
        .sum;
  }

  // Gets expense for the previous month (simplified comparison)
  double get lastMonthExpense {
    final now = DateTime.now();
    // Start of last month
    final startOfLastMonth = DateTime(now.year, now.month - 1, 1);
    // End of last month (day before start of current month)
    final endOfLastMonth = DateTime(now.year, now.month, 1).subtract(const Duration(milliseconds: 1));

    return _transactions
        .where((tx) =>
    tx.type == TransactionType.expense &&
        tx.date.isAfter(startOfLastMonth) &&
        tx.date.isBefore(endOfLastMonth))
        .map((tx) => tx.amount)
        .sum;
  }

  void addTransaction(Transaction transaction) {
    _transactions.add(transaction);
    _transactions.sort((a, b) => b.date.compareTo(a.date)); // Sort descending by date
    notifyListeners();
    // TODO: Implement Hive/sqflite persistence call
  }

  // Placeholder for other CRUD methods
  void editTransaction(Transaction transaction) {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      _transactions.sort((a, b) => b.date.compareTo(a.date));
      notifyListeners();
    }
  }

  void deleteTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}