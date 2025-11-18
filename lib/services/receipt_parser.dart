import 'dart:core';

import 'package:intl/intl.dart';
import 'package:expense/models/transaction.dart';
import 'package:expense/models/category.dart';

/// Lightweight heuristics to parse totals, dates and merchant from OCR text.

double? _parseTotal(String text) {
  // Find common total keywords followed by a number
  final totalRegex = RegExp(r'(total|amount|grand|net).*?(\d+[,.]?\d+[,.]?\d+|\d+[,.]?\d+)', 
    caseSensitive: false, multiLine: true);
  final match = totalRegex.firstMatch(text);
  if (match != null && match.groupCount >= 2) {
    final raw = match.group(2) ?? '';
    return _cleanNumber(raw);
  }

  // fallback: find all numbers (including decimals and thousands separators) and pick the largest
  final fallback = RegExp(r'\d+[,.]?\d+[,.]?\d+|\d+[,.]?\d+');
  final all = fallback.allMatches(text).map((m) => _cleanNumber(m.group(0) ?? '')).whereType<double>().toList();
  if (all.isNotEmpty) return all.reduce((a, b) => a > b ? a : b);
  return null;
}

double? _cleanNumber(String raw) {
  // Remove currency symbols and whitespace
  var s = raw.replaceAll(RegExp(r'[₹€$\s]|Rs\.?'), '').trim();
  
  // Try direct parse first
  try {
    return double.parse(s);
  } catch (_) {}
  
  // If that fails, handle thousands/decimal separators
  final dotIndex = s.lastIndexOf('.');
  final commaIndex = s.lastIndexOf(',');
  
  if (dotIndex > commaIndex) {
    // Dot is rightmost, so it's the decimal. Remove all commas (thousands).
    s = s.replaceAll(',', '');
  } else if (commaIndex > dotIndex && commaIndex >= 0) {
    // Comma is rightmost, so it's the decimal. Remove dots, replace comma with dot.
    s = s.replaceAll('.', '').replaceAll(',', '.');
  }

  try {
    return double.parse(s);
  } catch (_) {
    return null;
  }
}

DateTime? _parseDate(String text) {
  // Common date patterns: dd/mm/yyyy, dd-mm-yyyy, yyyy-mm-dd
  final dateRegex = RegExp(r'(\d{1,2}[\/\-\.\s]\d{1,2}[\/\-\.\s]\d{2,4})');
  final m = dateRegex.firstMatch(text);
  if (m != null) {
    final raw = m.group(1)!;
    final candidates = [
      DateFormat('d/M/yyyy'),
      DateFormat('dd/MM/yyyy'),
      DateFormat('d-M-yyyy'),
      DateFormat('yyyy-MM-dd'),
      DateFormat('d.M.yyyy'),
    ];
    for (final fmt in candidates) {
      try {
        return fmt.parseLoose(raw);
      } catch (_) {}
    }
  }
  return null;
}

String? _parseMerchant(String text) {
  // Merchant often appears in first few non-empty lines, filter out lines that look like dates or totals or phone numbers
  final lines = text.split(RegExp(r'\r?\n')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
  for (final line in lines.take(6)) {
    if (RegExp(r'\d{3,}').hasMatch(line) && line.length < 6) continue; // likely phone or code
    if (RegExp(r'total|amount|gst|tax|invoice|bill', caseSensitive: false).hasMatch(line)) continue;
    if (RegExp(r'\d{1,2}[/\-.\s]\d{1,2}[/\-.\s]\d{2,4}').hasMatch(line)) continue;
    // Probably merchant
    if (line.length >= 3 && line.length <= 60) return line;
  }
  return null;
}

/// Parse the OCR'd text into a minimal Transaction object using heuristics.
Transaction? parseTransactionFromText(String text) {
  final total = _parseTotal(text);
  if (total == null) return null; // need at least amount

  final date = _parseDate(text) ?? DateTime.now();
  final merchant = _parseMerchant(text);

  // Default to 'Other' category if no strong match
  final otherCat = mockCategories.firstWhere((c) => c.id == 'c15', orElse: () => mockCategories.last);

  return Transaction(
    amount: total,
    date: date,
    category: otherCat,
    description: merchant ?? 'Scanned receipt',
    type: TransactionType.expense,
    merchant: merchant,
    parsedFromOCR: true,
  );
}
