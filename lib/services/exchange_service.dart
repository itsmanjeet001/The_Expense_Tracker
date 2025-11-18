import 'dart:convert';
import 'package:http/http.dart' as http;

/// Very small exchange service with in-memory cache and online fetch.
class ExchangeService {
  final Map<String, Map<String, dynamic>> _cache = {}; // from -> {to: {rate, ts}}

  String _cacheKey(String from, String to) => '\$from|\$to';

  /// Get exchange rate from -> to. Returns null on failure.
  Future<double?> getRate(String from, String to) async {
    final key = _cacheKey(from, to);
    if (_cache.containsKey(key)) {
      final entry = _cache[key]!;
      return entry['rate'] as double?;
    }

    try {
      // Using exchangerate.host free API as a simple source.
      final uri = Uri.parse('https://api.exchangerate.host/convert?from=\$from&to=\$to');
      final resp = await http.get(uri).timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200) {
        final body = json.decode(resp.body) as Map<String, dynamic>;
        final info = body['info'] as Map<String, dynamic>?;
        final rate = info != null ? (info['rate'] as num).toDouble() : null;
        if (rate != null) {
          _cache[key] = {'rate': rate, 'ts': DateTime.now().toIso8601String()};
          return rate;
        }
      }
    } catch (_) {
      // ignore errors and return null to allow manual input/fallback
    }
    return null;
  }

  /// Check if we have cached rate
  double? cachedRate(String from, String to) {
    final key = _cacheKey(from, to);
    if (_cache.containsKey(key)) return _cache[key]!['rate'] as double?;
    return null;
  }
}
