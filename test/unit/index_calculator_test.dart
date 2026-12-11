import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/models/market_quote.dart';
import 'package:trading_app/services/index_calculator.dart';

import '../support/test_helpers.dart';

MarketQuote quote(String symbol, String close, String ltp, List<double> h) =>
    MarketQuote(
      symbol: symbol,
      ltp: d(ltp),
      previousPrice: d(ltp),
      previousClose: d(close),
      history: h,
      updatedAt: DateTime(2026, 1, 1),
    );

void main() {
  test('index sits at its base when every stock is at its previous close', () {
    final quotes = {
      'A': quote('A', '100', '100', [100, 100]),
      'B': quote('B', '900', '900', [900, 900]),
    };

    for (final index in [
      IndexCalculator.nifty(quotes),
      IndexCalculator.sensex(quotes),
    ]) {
      expect(index.level, closeTo(index.baseLevel, 1e-9));
      expect(index.change, d('0'));
      expect(index.changePercent, d('0'));
    }
  });

  test('NIFTY is equal-weighted and SENSEX is price-weighted', () {
    // A is up 10%, B is unchanged. B has nine times the price of A.
    final quotes = {
      'A': quote('A', '100', '110', [100, 110]),
      'B': quote('B', '900', '900', [900, 900]),
    };

    final nifty = IndexCalculator.nifty(quotes);
    expect(nifty.level, closeTo(24000 * 1.05, 0.001));
    expect(nifty.changePercent, d('5'));
    expect(nifty.history.first, closeTo(24000, 0.001));
    expect(nifty.history.last, closeTo(25200, 0.001));

    final sensex = IndexCalculator.sensex(quotes);
    expect(sensex.level, closeTo(79000 * 1.01, 0.001));
    expect(sensex.changePercent, d('1'));
  });

  test('indices are derived from the live feed and follow its ticks', () {
    final feed = manualFeed();
    final before = IndexCalculator.nifty(feed.snapshot);
    expect(before.history, hasLength(feed.snapshot['TCS']!.history.length));

    feed.tick();
    final after = IndexCalculator.nifty(feed.snapshot);

    expect(after.history.last, closeTo(after.level, 1e-6));
    expect(after.history, hasLength(before.history.length + 1));
    expect(after.level, isNot(before.level));
    feed.dispose();
  });
}
