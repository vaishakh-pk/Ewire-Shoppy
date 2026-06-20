import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  // Exchange rate from USD to INR
  static const double usdToInrRate = 83.0;

  static final _formatter = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String format(double usdValue) {
    final inrValue = usdValue * usdToInrRate;
    return _formatter.format(inrValue);
  }

  static String formatCompact(double usdValue) {
    final inrValue = usdValue * usdToInrRate;
    if (inrValue >= 100000) {
      return '₹${(inrValue / 100000).toStringAsFixed(1)}L';
    } else if (inrValue >= 1000) {
      return '₹${(inrValue / 1000).toStringAsFixed(1)}K';
    }
    return format(usdValue);
  }
}

