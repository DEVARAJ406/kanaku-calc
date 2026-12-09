import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyRateState {
  final Map<String, double> ratesFromUsd;
  final DateTime lastUpdated;
  final bool isLive;

  const CurrencyRateState({
    required this.ratesFromUsd,
    required this.lastUpdated,
    required this.isLive,
  });
}

class CurrencyService {
  CurrencyService._();
  static final CurrencyService instance = CurrencyService._();

  static const Map<String, double> defaultRatesFromUsd = {
    'USD': 1.0,
    'INR': 85.20,
    'EUR': 0.92,
    'GBP': 0.79,
    'AED': 3.6725,
    'SGD': 1.34,
    'JPY': 152.5,
    'AUD': 1.54,
    'CAD': 1.40,
  };

  static const Map<String, String> currencyNames = {
    'INR': 'Indian Rupee (₹)',
    'USD': 'US Dollar (\$)',
    'EUR': 'Euro (€)',
    'GBP': 'British Pound (£)',
    'AED': 'UAE Dirham (AED)',
    'SGD': 'Singapore Dollar (S\$)',
    'JPY': 'Japanese Yen (¥)',
    'AUD': 'Australian Dollar (A\$)',
    'CAD': 'Canadian Dollar (C\$)',
  };

  CurrencyRateState _current = CurrencyRateState(
    ratesFromUsd: defaultRatesFromUsd,
    lastUpdated: DateTime(2026, 12, 1),
    isLive: false,
  );

  CurrencyRateState get current => _current;

  double convert({
    required double amount,
    required String from,
    required String to,
  }) {
    final fromRate = _current.ratesFromUsd[from] ?? 1.0;
    final toRate = _current.ratesFromUsd[to] ?? 1.0;
    final usdAmount = amount / fromRate;
    return usdAmount * toRate;
  }

  Future<CurrencyRateState> refreshLiveRates() async {
    try {
      final resp = await http
          .get(Uri.parse('https://open.er-api.com/v6/latest/USD'))
          .timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final ratesMap = (data['rates'] as Map<String, dynamic>?) ?? {};
        final updated = <String, double>{};
        for (final key in defaultRatesFromUsd.keys) {
          final v = (ratesMap[key] as num?)?.toDouble();
          updated[key] = v ?? defaultRatesFromUsd[key]!;
        }
        _current = CurrencyRateState(
          ratesFromUsd: updated,
          lastUpdated: DateTime.now(),
          isLive: true,
        );
      }
    } catch (_) {
      // Keep offline fallback rates cleanly without throwing
    }
    return _current;
  }
}
