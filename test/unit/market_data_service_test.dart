import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_catalog.dart';
import 'package:trading_app/models/market_quote.dart';

import '../support/test_helpers.dart';

void main() {
  test('feed covers exactly the ten required stocks', () {
    final feed = manualFeed();
    expect(feed.snapshot.keys, StockCatalog.all.map((s) => s.symbol));
    expect(feed.snapshot, hasLength(10));
    feed.dispose();
  });

  test('every tick moves every stock and records its previous price', () {
    final feed = manualFeed();
    Map<String, MarketQuote>? published;
    final subscription = feed.updates.listen((q) => published = q);
    final before = feed.snapshot;

    feed.tick();

    expect(published, same(feed.snapshot));
    for (final quote in feed.snapshot.values) {
      final old = before[quote.symbol]!;
      expect(quote.previousPrice, old.ltp);
      expect(quote.ltp, isNot(old.ltp));
      expect(quote.history.last, double.parse(quote.ltp.toString()));
      expect(quote.change, quote.ltp - quote.previousClose);
    }
    subscription.cancel();
    feed.dispose();
  });

  test('prices stay on the tick grid, within ±10%, with bounded history', () {
    final feed = manualFeed();
    for (var i = 0; i < 2000; i++) {
      feed.tick();
      for (final q in feed.snapshot.values) {
        expect(q.ltp % d('0.05'), d('0'));
        expect(q.changePercent.abs() <= d('10'), isTrue);
      }
    }
    expect(feed.snapshot['LT']!.history, hasLength(120));
    feed.dispose();
  });

  testWidgets('timer delivers 1/s, then 5/s after switching live',
      (tester) async {
    final feed = manualFeed();
    var events = 0;
    final subscription = feed.updates.listen((_) => events++);

    feed.start();
    await tester.pump(const Duration(seconds: 2));
    expect(events, 2);

    feed.setUpdatesPerSecond(5);
    await tester.pump(const Duration(seconds: 2));
    expect(events, 12);

    subscription.cancel();
    feed.dispose();
  });
}
