import 'package:decimal/decimal.dart';

import '../core/utils/money.dart';

/// Immutable snapshot of one stock at one moment.
class MarketQuote {
  const MarketQuote({
    required this.symbol,
    required this.ltp,
    required this.previousPrice,
    required this.previousClose,
    required this.history,
    required this.updatedAt,
  });

  final String symbol;

  /// Last traded price.
  final Decimal ltp;

  /// LTP before the most recent tick.
  final Decimal previousPrice;

  /// Reference price for the day's movement.
  final Decimal previousClose;

  /// Recent prices, oldest first. For charts only, never for money maths.
  final List<double> history;

  final DateTime updatedAt;

  Decimal get change => ltp - previousClose;
  Decimal get changePercent => Money.percent(change, previousClose);
  bool get isUp => ltp >= previousClose;
}
