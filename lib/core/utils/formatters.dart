import 'package:decimal/decimal.dart';

/// Display formatting with Indian digit grouping (1,00,000.00).
abstract final class Formatters {
  static const String rupee = '₹';

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// A price or amount without the currency sign: 1,23,456.70
  static String number(Decimal value) {
    final rounded = value.round(scale: 2);
    final negative = rounded < Decimal.zero;
    final parts = rounded.abs().toStringAsFixed(2).split('.');
    return '${negative ? '-' : ''}${_group(parts[0])}.${parts[1]}';
  }

  /// Formats a chart value. Only for display of derived figures, never for
  /// money that is stored or traded.
  static String fromDouble(double value) =>
      number(Decimal.parse(value.toStringAsFixed(2)));

  /// ₹1,23,456.70, or with [signed] +₹10.00 / -₹10.00.
  static String inr(Decimal value, {bool signed = false}) {
    final rounded = value.round(scale: 2);
    var sign = '';
    if (rounded < Decimal.zero) {
      sign = '-';
    } else if (signed && rounded > Decimal.zero) {
      sign = '+';
    }
    return '$sign$rupee${number(rounded.abs())}';
  }

  /// +12.35 / -4.10 / 0.00, without the currency sign.
  static String signedNumber(Decimal value) {
    final sign = value.round(scale: 2) > Decimal.zero ? '+' : '';
    return '$sign${number(value)}';
  }

  /// +1.25% / -0.40% / 0.00%
  static String percent(Decimal value) {
    final rounded = value.round(scale: 2);
    final sign = rounded > Decimal.zero ? '+' : '';
    return '$sign${rounded.toStringAsFixed(2)}%';
  }

  /// +12.35 (+0.42%)
  static String change(Decimal amount, Decimal percentValue) {
    final sign = amount.round(scale: 2) > Decimal.zero ? '+' : '';
    return '$sign${number(amount)} (${percent(percentValue)})';
  }

  static String dateTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(t.day)} ${_months[t.month - 1]} ${t.year}, '
        '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }

  static String _group(String digits) {
    if (digits.length <= 3) return digits;
    final tail = digits.substring(digits.length - 3);
    var head = digits.substring(0, digits.length - 3);
    final groups = <String>[];
    while (head.length > 2) {
      groups.insert(0, head.substring(head.length - 2));
      head = head.substring(0, head.length - 2);
    }
    groups.insert(0, head);
    return '${groups.join(',')},$tail';
  }
}
