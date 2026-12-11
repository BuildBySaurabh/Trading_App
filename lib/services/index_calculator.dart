import 'package:decimal/decimal.dart';

import '../models/market_quote.dart';

/// A simulated index derived from the ten stocks in the feed.
/// Display only: it is not real market data and nothing trades on it.
class MarketIndex {
  const MarketIndex({
    required this.name,
    required this.level,
    required this.baseLevel,
    required this.history,
  });

  final String name;
  final double level;
  final double baseLevel;

  /// Recent levels, oldest first.
  final List<double> history;

  double get _changeValue => level - baseLevel;

  Decimal get levelDecimal => _dec(level);
  Decimal get change => _dec(_changeValue);
  Decimal get changePercent => _dec(_changeValue / baseLevel * 100);

  static Decimal _dec(double value) => Decimal.parse(value.toStringAsFixed(2));
}

abstract final class IndexCalculator {
  static const String niftyName = 'NIFTY 50';
  static const String sensexName = 'SENSEX';
  static const double niftyBase = 24000;
  static const double sensexBase = 79000;

  /// Equal-weighted: every stock counts the same.
  static MarketIndex nifty(Map<String, MarketQuote> quotes) => _build(
        niftyName,
        niftyBase,
        quotes,
        priceWeighted: false,
      );

  /// Price-weighted: stocks with a higher previous close count for more.
  static MarketIndex sensex(Map<String, MarketQuote> quotes) => _build(
        sensexName,
        sensexBase,
        quotes,
        priceWeighted: true,
      );

  static MarketIndex _build(
    String name,
    double base,
    Map<String, MarketQuote> quotes, {
    required bool priceWeighted,
  }) {
    final list = quotes.values.toList();
    if (list.isEmpty) {
      return MarketIndex(
        name: name,
        level: base,
        baseLevel: base,
        history: const [],
      );
    }

    double weight(MarketQuote q) => priceWeighted ? q.previousClose.toDouble() : 1;
    final totalWeight = list.fold<double>(0, (sum, q) => sum + weight(q));

    // Weighted average of each stock's price relative to its previous close.
    double levelFor(double Function(MarketQuote) price) {
      var sum = 0.0;
      for (final q in list) {
        sum += weight(q) * price(q) / q.previousClose.toDouble();
      }
      return base * sum / totalWeight;
    }

    var length = list.first.history.length;
    for (final q in list) {
      if (q.history.length < length) length = q.history.length;
    }
    final history = <double>[
      for (var i = 0; i < length; i++)
        levelFor((q) => q.history[q.history.length - length + i]),
    ];

    return MarketIndex(
      name: name,
      level: levelFor((q) => q.ltp.toDouble()),
      baseLevel: base,
      history: List.unmodifiable(history),
    );
  }
}
