import 'package:intl/intl.dart';

class AppFormatters {
  static String currency(
    double amount, {
    String symbol = '₹',
    bool showDecimals = true,
  }) {
    final formatter = NumberFormat.currency(
      locale: 'en_IN',
      symbol: symbol,
      decimalDigits: showDecimals ? 2 : 0,
    );
    return formatter.format(amount);
  }

  static String compactCurrency(double amount, {String symbol = '₹'}) {
    if (amount >= 10000000) {
      return '$symbol${(amount / 10000000).toStringAsFixed(2)} Cr';
    }
    if (amount >= 100000) {
      return '$symbol${(amount / 100000).toStringAsFixed(2)} L';
    }
    return currency(amount, symbol: symbol, showDecimals: amount % 1 != 0);
  }

  static String number(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  static String date(DateTime value, String format) {
    try {
      return DateFormat(format).format(value);
    } catch (_) {
      return DateFormat('dd/MM/yyyy').format(value);
    }
  }
}
