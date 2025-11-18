import 'package:flutter_test/flutter_test.dart';
import 'package:expense/services/receipt_parser.dart';
import 'package:expense/services/categoriser_service.dart';

void main() {
  group('Receipt Parser Tests', () {
    test('Parse total from simple receipt text', () {
      const text = '''
        STARBUCKS COFFEE
        Date: 10/11/2025
        
        Coffee        150
        Sandwich      200
        
        TOTAL: 350.00
      ''';
      
      final tx = parseTransactionFromText(text);
      expect(tx, isNotNull);
      expect(tx!.amount, 350.0);
      expect(tx.parsedFromOCR, true);
    });

    test('Parse date from receipt', () {
      const text = '''
        MERCHANT XYZ
        Date: 15/11/2025
        Total: 500
      ''';
      
      final tx = parseTransactionFromText(text);
      expect(tx, isNotNull);
      expect(tx!.date.day, 15);
      expect(tx.date.month, 11);
    });

    test('Parse merchant name from receipt', () {
      const text = '''
        INDIAN COFFEE HOUSE
        New Delhi
        
        Item 1: 100
        Item 2: 200
        Total: 300
      ''';
      
      final tx = parseTransactionFromText(text);
      expect(tx, isNotNull);
      expect(tx!.merchant, isNotNull);
      expect(tx.merchant!.toLowerCase(), contains('coffee'));
    });

    test('Handle INR symbol in amount', () {
      const text = '''
        STORE NAME
        Total: ₹500.50
      ''';
      
      final tx = parseTransactionFromText(text);
      expect(tx, isNotNull);
      expect(tx!.amount, 500.50);
    });

    test('Handle comma-separated amounts', () {
      const text = '''
        OUTLET
        Total Amount: Rs. 1,250.75
      ''';
      
      final tx = parseTransactionFromText(text);
      expect(tx, isNotNull);
      expect(tx!.amount, 1250.75);
    });

    test('Return null if no total found', () {
      const text = '''
        Random text without any amount
        Just some words here
      ''';
      
      final tx = parseTransactionFromText(text);
      expect(tx, isNull);
    });
  });

  group('Categoriser Tests', () {
    late CategorizerService categorizer;

    setUp(() {
      categorizer = CategorizerService();
    });

    test('Categorise grocery store correctly', () {
      final (cat, confidence) = categorizer.suggestCategory('Big Bazaar Supermarket', rawText: 'grocery items');
      expect(cat, isNotNull);
      expect(cat!.id, 'c1'); // Groceries
      expect(confidence, greaterThan(0.0));
    });

    test('Categorise travel/flight correctly', () {
      final (cat, confidence) = categorizer.suggestCategory('Indigo Airlines', rawText: 'flight booking');
      expect(cat, isNotNull);
      expect(cat!.id, 'c2'); // Travel
      expect(confidence, greaterThan(0.0));
    });

    test('Categorise fuel station correctly', () {
      final (cat, confidence) = categorizer.suggestCategory('Indian Oil Petrol Pump', rawText: 'fuel');
      expect(cat, isNotNull);
      expect(cat!.id, 'c3'); // Car
    });

    test('Categorise gym correctly', () {
      final (cat, confidence) = categorizer.suggestCategory('Gold\'s Gym', rawText: 'monthly fitness');
      expect(cat, isNotNull);
      expect(cat!.id, 'c11'); // Gym
    });

    test('Add custom rule and categorise', () {
      categorizer.addRule('c15', ['pizzahut', 'dominos', 'food delivery']);
      final (cat, confidence) = categorizer.suggestCategory('PizzaHut Delivery', rawText: 'food order');
      expect(cat, isNotNull);
      expect(confidence, greaterThan(0.0));
    });

    test('Get rules for category', () {
      final rules = categorizer.getRules('c1'); // Groceries
      expect(rules, isNotNull);
      expect(rules!.contains('grocery'), true);
    });

    test('Clear rules for category', () {
      categorizer.clearRules('c1');
      final rules = categorizer.getRules('c1');
      expect(rules, isNull);
    });

    test('Handle unknown merchant gracefully', () {
      final (cat, confidence) = categorizer.suggestCategory('RandomStoreXYZ123', rawText: '');
      // Should return null or low confidence
      expect(confidence, lessThanOrEqualTo(0.5));
    });
  });
}
