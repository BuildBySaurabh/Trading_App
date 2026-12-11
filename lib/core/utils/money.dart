import 'package:decimal/decimal.dart';

/// Decimal helpers. All rounding in the app goes through here and uses
/// round-half-away-from-zero.
abstract final class Money {
  static final Decimal _paisa = Decimal.parse('0.01');
  static final Decimal _hundred = Decimal.fromInt(100);

  /// Exact conversion from an integer number of paise to rupees.
  static Decimal fromPaise(int paise) => Decimal.fromInt(paise) * _paisa;

  static Decimal times(Decimal price, int quantity) =>
      price * Decimal.fromInt(quantity);

  /// numerator / denominator rounded to [scale] decimal places.
  /// Returns zero when the denominator is zero.
  static Decimal divide(
    Decimal numerator,
    Decimal denominator, {
    int scale = 2,
  }) {
    if (denominator == Decimal.zero) return Decimal.zero;
    return (numerator / denominator)
        .toDecimal(scaleOnInfinitePrecision: scale + 6)
        .round(scale: scale);
  }

  /// [part] as a percentage of [whole], to two decimal places.
  static Decimal percent(Decimal part, Decimal whole) =>
      divide(part * _hundred, whole);
}
