import 'package:decimal/decimal.dart';

import '../core/utils/money.dart';

/// A position in one stock.
///
/// The total cost is stored rather than the average price, so repeated buys and
/// partial sells never accumulate rounding drift.
class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.invested,
  });

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
        symbol: json['symbol'] as String,
        quantity: json['quantity'] as int,
        invested: Decimal.parse(json['invested'] as String),
      );

  final String symbol;
  final int quantity;

  /// Total cost of the shares currently held.
  final Decimal invested;

  Decimal get averagePrice =>
      Money.divide(invested, Decimal.fromInt(quantity), scale: 4);

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'invested': invested.toString(),
      };
}
