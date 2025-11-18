import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Account {
  final String id;
  final String name; // e.g. Cash, HDFC Card, Paytm
  final String type; // cash, card, bank, upi
  final String currency; // ISO code, e.g. INR
  final Color color;

  Account({
    required this.name,
    required this.type,
    this.currency = 'INR',
    this.color = Colors.blue,
  }) : id = _uuid.v4();
}

// Example mock accounts
final List<Account> mockAccounts = [
  Account(name: 'Cash Wallet', type: 'cash', currency: 'INR', color: Colors.orange),
  Account(name: 'HDFC Card', type: 'card', currency: 'INR', color: Colors.purple),
  Account(name: 'UPI Wallet', type: 'upi', currency: 'INR', color: Colors.teal),
  Account(name: 'Savings (Bank)', type: 'bank', currency: 'INR', color: Colors.green),
];
