import '../models/category.dart';

/// Simple rule-based categoriser that matches keywords to categories.
class CategorizerService {
  late final Map<String, List<String>> _rules;

  CategorizerService() {
    _rules = _initDefaultRules();
  }

  /// Initialize default keyword rules for common Indian merchants and patterns.
  Map<String, List<String>> _initDefaultRules() {
    return {
      'c1': ['grocery', 'supermarket', 'dm', 'more', 'big bazaar', 'flipkart', 'amazon', 'food', 'vegetables', 'fruits', 'milk', 'bread'],
      'c2': ['uber', 'ola', 'flight', 'airline', 'railway', 'train', 'bus', 'taxi', 'travel', 'booking', 'hotels', 'airbnb'],
      'c3': ['petrol', 'diesel', 'fuel', 'car', 'auto', 'mechanic', 'spare', 'tire', 'driving', 'parking'],
      'c4': ['rent', 'landlord', 'home', 'maintenance', 'property', 'utilities', 'plumber', 'electrician', 'painting'],
      'c5': ['insurance', 'premium', 'policy', 'claim', 'coverage'],
      'c6': ['school', 'college', 'course', 'tuition', 'books', 'fees', 'coaching', 'exam'],
      'c7': ['ads', 'marketing', 'social', 'boost', 'promotion', 'campaign'],
      'c8': ['shopping', 'mall', 'store', 'clothes', 'fashion', 'shoes', 'dress', 'apparel', 'zara', 'h&m'],
      'c9': ['internet', 'wifi', 'broadband', 'telecom', 'airtel', 'jio', 'bsnl', 'connection'],
      'c10': ['water', 'bill', 'utility', 'tanker', 'supply', 'municipality'],
      'c11': ['gym', 'fitness', 'exercise', 'yoga', 'trainer', 'sports'],
      'c13': ['subscription', 'netflix', 'spotify', 'aws', 'app store', 'google play', 'annual', 'monthly fee'],
      'c14': ['vacation', 'resort', 'beach', 'mountain', 'tour', 'holiday', 'trip', 'resort'],
    };
  }

  /// Suggest a category based on merchant name and optional raw text.
  /// Returns category ID and confidence score (0.0 to 1.0).
  (Category?, double) suggestCategory(String merchant, {String? rawText = '', List<Category>? categories}) {
    categories ??= mockCategories;
    final searchText = (merchant + ' ' + (rawText ?? '')).toLowerCase();
    
    double bestScore = 0.0;
    String? bestCategoryId;

    for (final entry in _rules.entries) {
      final categoryId = entry.key;
      final keywords = entry.value;
      
      int matchCount = 0;
      for (final kw in keywords) {
        if (searchText.contains(kw.toLowerCase())) matchCount++;
      }
      
      final score = keywords.isNotEmpty ? matchCount / keywords.length : 0.0;
      if (score > bestScore) {
        bestScore = score;
        bestCategoryId = categoryId;
      }
    }

    if (bestCategoryId != null) {
      final cat = categories.firstWhere((c) => c.id == bestCategoryId, orElse: () => mockCategories.last);
      return (cat, bestScore);
    }
    return (null, 0.0);
  }

  /// Add a custom rule for a category.
  void addRule(String categoryId, List<String> keywords) {
    if (_rules.containsKey(categoryId)) {
      _rules[categoryId]?.addAll(keywords);
    } else {
      _rules[categoryId] = keywords;
    }
  }

  /// Get rules for a category.
  List<String>? getRules(String categoryId) => _rules[categoryId];

  /// Get all rules.
  Map<String, List<String>> getAllRules() => _rules;

  /// Clear rules for a category.
  void clearRules(String categoryId) => _rules.remove(categoryId);
}
