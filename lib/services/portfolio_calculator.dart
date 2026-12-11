import 'package:decimal/decimal.dart';

import '../core/utils/money.dart';
import '../models/app_settings.dart';
import '../models/holding.dart';
import '../models/portfolio.dart';

/// Pure valuation and sorting of holdings.
abstract final class PortfolioCalculator {
  static HoldingValuation value(Holding holding, Decimal ltp) {
    final current = Money.times(ltp, holding.quantity);
    final pnl = current - holding.invested;
    return HoldingValuation(
      holding: holding,
      ltp: ltp,
      currentValue: current,
      pnl: pnl,
      pnlPercent: Money.percent(pnl, holding.invested),
    );
  }

  static PortfolioSummary summarise(Iterable<HoldingValuation> valuations) {
    var invested = Decimal.zero;
    var current = Decimal.zero;
    for (final v in valuations) {
      invested += v.holding.invested;
      current += v.currentValue;
    }
    final pnl = current - invested;
    return PortfolioSummary(
      invested: invested,
      currentValue: current,
      pnl: pnl,
      pnlPercent: Money.percent(pnl, invested),
    );
  }

  static List<HoldingValuation> sort(
    Iterable<HoldingValuation> valuations,
    HoldingSort by, {
    required bool ascending,
  }) {
    int compare(HoldingValuation a, HoldingValuation b) {
      final primary = switch (by) {
        HoldingSort.name => a.holding.symbol.compareTo(b.holding.symbol),
        HoldingSort.currentValue => a.currentValue.compareTo(b.currentValue),
        HoldingSort.pnl => a.pnl.compareTo(b.pnl),
      };
      final result = ascending ? primary : -primary;
      return result != 0
          ? result
          : a.holding.symbol.compareTo(b.holding.symbol);
    }

    return valuations.toList()..sort(compare);
  }
}
