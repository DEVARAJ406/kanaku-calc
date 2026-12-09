import 'package:intl/intl.dart';

class CurrencyOption {
  final String code;
  final String symbol;
  final String name;
  /// Approximate value of 1 unit of this currency in INR (offline fallback).
  final double rateInInr;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
    required this.rateInInr,
  });
}

class AppFormatters {
  static const List<CurrencyOption> currencies = [
    CurrencyOption(code: 'INR', symbol: '₹', name: 'Indian Rupee', rateInInr: 1.0),
    CurrencyOption(code: 'USD', symbol: '\$', name: 'US Dollar', rateInInr: 85.0),
    CurrencyOption(code: 'EUR', symbol: '€', name: 'Euro', rateInInr: 91.5),
    CurrencyOption(code: 'GBP', symbol: '£', name: 'British Pound', rateInInr: 108.0),
    CurrencyOption(code: 'AED', symbol: 'AED ', name: 'UAE Dirham', rateInInr: 23.15),
    CurrencyOption(code: 'SGD', symbol: 'S\$', name: 'Singapore Dollar', rateInInr: 63.5),
    CurrencyOption(code: 'JPY', symbol: '¥', name: 'Japanese Yen', rateInInr: 0.56),
  ];

  static String symbolFor(String code) {
    return currencies
        .firstWhere((c) => c.code == code, orElse: () => currencies.first)
        .symbol;
  }

  static String formatMoney(
    double value, {
    String currencyCode = 'INR',
    bool indianFormat = true,
    int decimals = 0,
    bool compact = false,
  }) {
    final symbol = symbolFor(currencyCode);
    final isNeg = value < 0;
    final absVal = value.abs();

    if (compact && indianFormat && currencyCode == 'INR') {
      if (absVal >= 1e7) {
        return '${isNeg ? '-' : ''}$symbol${(absVal / 1e7).toStringAsFixed(2)} Cr';
      }
      if (absVal >= 1e5) {
        return '${isNeg ? '-' : ''}$symbol${(absVal / 1e5).toStringAsFixed(2)} L';
      }
    } else if (compact) {
      if (absVal >= 1e9) {
        return '${isNeg ? '-' : ''}$symbol${(absVal / 1e9).toStringAsFixed(2)}B';
      }
      if (absVal >= 1e6) {
        return '${isNeg ? '-' : ''}$symbol${(absVal / 1e6).toStringAsFixed(2)}M';
      }
    }

    final locale = indianFormat ? 'en_IN' : 'en_US';
    final pattern = decimals > 0
        ? '#,##0.${'0' * decimals}'
        : '#,##0';
    final formatter = NumberFormat(pattern, locale);
    return '${isNeg ? '-' : ''}$symbol${formatter.format(absVal)}';
  }

  static String formatNumber(
    double value, {
    bool indianFormat = true,
    int decimals = 2,
  }) {
    if (value == value.roundToDouble() && decimals == 0) {
      return NumberFormat('#,##0', indianFormat ? 'en_IN' : 'en_US')
          .format(value);
    }
    final pattern = decimals > 0 ? '#,##0.${'0' * decimals}' : '#,##0';
    return NumberFormat(pattern, indianFormat ? 'en_IN' : 'en_US').format(value);
  }

  static String formatDisplayResult(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value.abs() >= 1e12 || (value != 0 && value.abs() < 1e-7)) {
      return value.toStringAsExponential(6);
    }
    if ((value - value.roundToDouble()).abs() < 1e-10) {
      return value.round().toString();
    }
    final str = value.toStringAsFixed(8);
    return str.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
