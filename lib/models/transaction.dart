import 'category.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

enum TransactionType { expense, income }

class Transaction {
  final String id;
  final double amount;
  final DateTime date;
  final Category category;
  final String description;
  final TransactionType type;

  // Extended fields for multi-currency / scanning
  final String currency; // ISO 4217, e.g. INR, USD
  final String? accountId; // cash, upi, card identifiers
  final List<String> tags;
  final String? merchant;
  final String? scannedImagePath;
  final bool parsedFromOCR;
  final double? exchangeRateToBase; // optional cached rate to convert to app base currency

  Transaction({
    String? id,
    required this.amount,
    required this.date,
    required this.category,
    this.description = '',
    required this.type,
    this.currency = 'INR',
    this.accountId,
    this.tags = const [],
    this.merchant,
    this.scannedImagePath,
    this.parsedFromOCR = false,
    this.exchangeRateToBase,
  }) : id = id ?? uuid.v4();

  Transaction copyWith({
    String? id,
    double? amount,
    DateTime? date,
    Category? category,
    String? description,
    TransactionType? type,
    String? currency,
    String? accountId,
    List<String>? tags,
    String? merchant,
    String? scannedImagePath,
    bool? parsedFromOCR,
    double? exchangeRateToBase,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      description: description ?? this.description,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      accountId: accountId ?? this.accountId,
      tags: tags ?? this.tags,
      merchant: merchant ?? this.merchant,
      scannedImagePath: scannedImagePath ?? this.scannedImagePath,
      parsedFromOCR: parsedFromOCR ?? this.parsedFromOCR,
      exchangeRateToBase: exchangeRateToBase ?? this.exchangeRateToBase,
    );
  }
}