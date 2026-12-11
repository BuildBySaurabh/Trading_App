import 'package:decimal/decimal.dart';

import '../core/utils/money.dart';

enum OrderSide {
  buy('Buy'),
  sell('Sell');

  const OrderSide(this.label);

  final String label;
}

/// A completed (executed) market order.
class Order {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.timestamp,
    this.realisedPnl,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final pnl = json['realisedPnl'] as String?;
    return Order(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      side: OrderSide.values.byName(json['side'] as String),
      quantity: json['quantity'] as int,
      price: Decimal.parse(json['price'] as String),
      timestamp: DateTime.parse(json['timestamp'] as String),
      realisedPnl: pnl == null ? null : Decimal.parse(pnl),
    );
  }

  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// Execution price (the LTP at submission).
  final Decimal price;

  final DateTime timestamp;

  /// Profit or loss locked in by a sell. Null for buys.
  final Decimal? realisedPnl;

  Decimal get value => Money.times(price, quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'symbol': symbol,
        'side': side.name,
        'quantity': quantity,
        'price': price.toString(),
        'timestamp': timestamp.toIso8601String(),
        'realisedPnl': realisedPnl?.toString(),
      };
}
