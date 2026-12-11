import 'package:decimal/decimal.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/stock_catalog.dart';
import 'holding.dart';
import 'order.dart';

/// Everything money related. Persisted as one record so that wallet, holdings
/// and order history can never disagree after a restart.
class Account {
  const Account({
    required this.cash,
    this.holdings = const {},
    this.orders = const [],
  });

  factory Account.initial() =>
      Account(cash: Decimal.parse(AppConstants.initialCash));

  factory Account.fromJson(Map<String, dynamic> json) {
    final holdings = (json['holdings'] as List<dynamic>)
        .map((e) => Holding.fromJson(e as Map<String, dynamic>))
        .where((h) => StockCatalog.contains(h.symbol));
    return Account(
      cash: Decimal.parse(json['cash'] as String),
      holdings: {for (final h in holdings) h.symbol: h},
      orders: (json['orders'] as List<dynamic>)
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final Decimal cash;
  final Map<String, Holding> holdings;

  /// Newest first.
  final List<Order> orders;

  int quantityOf(String symbol) => holdings[symbol]?.quantity ?? 0;

  Map<String, dynamic> toJson() => {
        'cash': cash.toString(),
        'holdings': holdings.values.map((h) => h.toJson()).toList(),
        'orders': orders.map((o) => o.toJson()).toList(),
      };
}

/// A holding priced at a particular LTP.
class HoldingValuation {
  const HoldingValuation({
    required this.holding,
    required this.ltp,
    required this.currentValue,
    required this.pnl,
    required this.pnlPercent,
  });

  final Holding holding;
  final Decimal ltp;
  final Decimal currentValue;
  final Decimal pnl;
  final Decimal pnlPercent;
}

/// Totals across all holdings.
class PortfolioSummary {
  const PortfolioSummary({
    required this.invested,
    required this.currentValue,
    required this.pnl,
    required this.pnlPercent,
  });

  final Decimal invested;
  final Decimal currentValue;
  final Decimal pnl;
  final Decimal pnlPercent;
}

/// One holding's share of the portfolio's current value.
class AllocationSlice {
  const AllocationSlice({
    required this.symbol,
    required this.value,
    required this.fraction,
  });

  final String symbol;
  final Decimal value;

  /// 0.0 to 1.0. For drawing only.
  final double fraction;
}
