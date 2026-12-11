import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/money.dart';
import '../models/portfolio.dart';
import '../services/portfolio_calculator.dart';
import 'market_provider.dart';
import 'settings_provider.dart';
import 'trading_provider.dart';

/// Live valuation of one holding, or null if the stock is not held.
final holdingValuationProvider =
    Provider.family<HoldingValuation?, String>((ref, symbol) {
  final holding = ref.watch(
    accountProvider.select((a) => a.holdings[symbol]),
  );
  if (holding == null) return null;
  final ltp = ref.watch(quoteProvider(symbol).select((q) => q.ltp));
  return PortfolioCalculator.value(holding, ltp);
});

final portfolioSummaryProvider = Provider<PortfolioSummary>((ref) {
  final holdings = ref.watch(accountProvider.select((a) => a.holdings));
  final quotes = ref.watch(marketProvider);
  return PortfolioCalculator.summarise(
    holdings.values.map(
      (h) => PortfolioCalculator.value(h, quotes[h.symbol]!.ltp),
    ),
  );
});

/// Held symbols in display order, comma separated. A String compares by value,
/// so the list rebuilds only when the order actually changes.
final sortedHoldingSymbolsProvider = Provider<String>((ref) {
  final holdings = ref.watch(accountProvider.select((a) => a.holdings));
  final sort = ref.watch(settingsProvider.select((s) => s.holdingSort));
  final ascending =
      ref.watch(settingsProvider.select((s) => s.sortAscending));
  final quotes = ref.watch(marketProvider);
  final sorted = PortfolioCalculator.sort(
    holdings.values.map(
      (h) => PortfolioCalculator.value(h, quotes[h.symbol]!.ltp),
    ),
    sort,
    ascending: ascending,
  );
  return sorted.map((v) => v.holding.symbol).join(',');
});

/// Portfolio value over the ticks the feed still remembers, at today's
/// quantities. This is not a record of past portfolio value: it shows how the
/// current holdings have moved recently.
final portfolioHistoryProvider = Provider<List<double>>((ref) {
  final holdings = ref.watch(accountProvider.select((a) => a.holdings));
  if (holdings.isEmpty) return const [];
  final quotes = ref.watch(marketProvider);

  var length = quotes[holdings.keys.first]!.history.length;
  for (final symbol in holdings.keys) {
    final n = quotes[symbol]!.history.length;
    if (n < length) length = n;
  }
  return [
    for (var i = 0; i < length; i++)
      holdings.values.fold<double>(0, (sum, h) {
        final history = quotes[h.symbol]!.history;
        return sum + history[history.length - length + i] * h.quantity;
      }),
  ];
});

/// Each holding's share of current portfolio value, largest first.
final allocationProvider = Provider<List<AllocationSlice>>((ref) {
  final holdings = ref.watch(accountProvider.select((a) => a.holdings));
  final quotes = ref.watch(marketProvider);
  final valuations = [
    for (final h in holdings.values)
      PortfolioCalculator.value(h, quotes[h.symbol]!.ltp),
  ];
  var total = Decimal.zero;
  for (final v in valuations) {
    total += v.currentValue;
  }
  final slices = [
    for (final v in valuations)
      AllocationSlice(
        symbol: v.holding.symbol,
        value: v.currentValue,
        fraction: Money.divide(v.currentValue, total, scale: 4).toDouble(),
      ),
  ]..sort((a, b) => b.value.compareTo(a.value));
  return slices;
});
