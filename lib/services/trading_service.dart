import 'package:decimal/decimal.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/stock_catalog.dart';
import '../core/errors/app_exceptions.dart';
import '../core/utils/formatters.dart';
import '../core/utils/money.dart';
import '../models/holding.dart';
import '../models/order.dart';
import '../models/portfolio.dart';

class TradeResult {
  const TradeResult(this.account, this.order);

  final Account account;
  final Order order;
}

/// Pure trading rules. No Flutter, storage or clock dependencies.
class TradingService {
  const TradingService();

  /// A positive whole number within limits, or null.
  static int? parseQuantity(String input) {
    final text = input.trim();
    if (!RegExp(r'^[0-9]{1,7}$').hasMatch(text)) return null;
    final value = int.parse(text);
    if (value <= 0 || value > AppConstants.maxOrderQuantity) return null;
    return value;
  }

  /// The reason an order would be rejected, or null if it is acceptable.
  TradeException? validate({
    required Account account,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Decimal price,
  }) {
    if (!StockCatalog.contains(symbol)) {
      return TradeException(TradeError.unknownSymbol, 'Unknown stock $symbol.');
    }
    if (quantity <= 0 || quantity > AppConstants.maxOrderQuantity) {
      return const TradeException(
        TradeError.invalidQuantity,
        'Enter a whole number of shares greater than zero.',
      );
    }
    if (price <= Decimal.zero) {
      return const TradeException(
        TradeError.invalidPrice,
        'No valid market price is available.',
      );
    }
    switch (side) {
      case OrderSide.buy:
        final cost = Money.times(price, quantity);
        if (cost > account.cash) {
          return TradeException(
            TradeError.insufficientFunds,
            'Insufficient balance. You need '
            '${Formatters.inr(cost - account.cash)} more.',
          );
        }
      case OrderSide.sell:
        final owned = account.quantityOf(symbol);
        if (quantity > owned) {
          return TradeException(
            TradeError.insufficientHoldings,
            owned == 0
                ? 'You do not own any $symbol shares to sell.'
                : 'You can sell at most $owned $symbol shares.',
          );
        }
    }
    return null;
  }

  /// Applies a market order and returns the new account state.
  /// Throws [TradeException] and changes nothing if the order is invalid.
  TradeResult execute({
    required Account account,
    required String orderId,
    required String symbol,
    required OrderSide side,
    required int quantity,
    required Decimal price,
    required DateTime timestamp,
  }) {
    if (account.orders.any((o) => o.id == orderId)) {
      throw const TradeException(
        TradeError.duplicateOrder,
        'This order has already been placed.',
      );
    }
    final problem = validate(
      account: account,
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: price,
    );
    if (problem != null) throw problem;

    final value = Money.times(price, quantity);
    final holdings = Map<String, Holding>.of(account.holdings);
    final existing = holdings[symbol];
    var cash = account.cash;
    Decimal? realisedPnl;

    switch (side) {
      case OrderSide.buy:
        cash -= value;
        holdings[symbol] = Holding(
          symbol: symbol,
          quantity: (existing?.quantity ?? 0) + quantity,
          invested: (existing?.invested ?? Decimal.zero) + value,
        );
      case OrderSide.sell:
        final held = existing!;
        // Release cost in proportion to the shares sold. A full exit releases
        // exactly what is left, so no paise are stranded.
        final costReleased = quantity == held.quantity
            ? held.invested
            : Money.divide(
                held.invested * Decimal.fromInt(quantity),
                Decimal.fromInt(held.quantity),
              );
        cash += value;
        realisedPnl = value - costReleased;
        if (quantity == held.quantity) {
          holdings.remove(symbol);
        } else {
          holdings[symbol] = Holding(
            symbol: symbol,
            quantity: held.quantity - quantity,
            invested: held.invested - costReleased,
          );
        }
    }

    final order = Order(
      id: orderId,
      symbol: symbol,
      side: side,
      quantity: quantity,
      price: price,
      timestamp: timestamp,
      realisedPnl: realisedPnl,
    );
    return TradeResult(
      Account(
        cash: cash,
        holdings: Map.unmodifiable(holdings),
        orders: List.unmodifiable([order, ...account.orders]),
      ),
      order,
    );
  }
}
