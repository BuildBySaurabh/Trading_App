import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color background = Color(0xFF090D14);
  static const Color surface = Color(0xFF111722);
  static const Color surfaceAlt = Color(0xFF171F2C);
  static const Color hover = Color(0xFF1B2535);
  static const Color border = Color(0xFF273244);
  static const Color textPrimary = Color(0xFFF5F7FB);
  static const Color textSecondary = Color(0xFF98A3B5);
  static const Color positive = Color(0xFF00C087);
  static const Color negative = Color(0xFFF04452);
  static const Color accent = Color(0xFF668CFF);
  static const Color warning = Color(0xFFE6A23C);

  /// Sell actions. Not red: red is reserved for losses and errors.
  static const Color sell = Color(0xFFE8893C);

  /// Category colours for charts. Deliberately avoids green and red, which are
  /// reserved for gains and losses.
  static const List<Color> series = [
    Color(0xFF668CFF),
    Color(0xFFA78BFA),
    Color(0xFFF2B84B),
    Color(0xFF5BC0DE),
    Color(0xFFF59E6C),
    Color(0xFF8FA3C4),
    Color(0xFFC084FC),
    Color(0xFF7DB3E8),
    Color(0xFFD4A5A5),
    Color(0xFFB8C46A),
  ];

  /// Green for gains, red for losses, muted for no change.
  static Color movement(Decimal value) {
    if (value > Decimal.zero) return positive;
    if (value < Decimal.zero) return negative;
    return textSecondary;
  }
}
