import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/models/order.dart';
import 'package:trading_app/providers/holdings_provider.dart';
import 'package:trading_app/providers/trading_provider.dart';
import 'package:trading_app/services/storage_service.dart';

import '../support/test_helpers.dart';

void main() {
  Future<void> buy(ProviderContainer container, String symbol, int quantity) =>
      container.read(accountProvider.notifier).placeOrder(
            orderId: 'o-$symbol',
            symbol: symbol,
            side: OrderSide.buy,
            quantity: quantity,
          );

  test('portfolio history is built from the feed at current quantities',
      () async {
    final feed = manualFeed();
    final container = createContainer(InMemoryKeyValueStore(), feed);
    addTearDown(container.dispose);
    addTearDown(feed.dispose);

    await buy(container, 'SBIN', 3);
    expect(container.read(portfolioHistoryProvider), hasLength(60));

    feed.tick();
    feed.tick();

    final history = container.read(portfolioHistoryProvider);
    final sbin = feed.quoteFor('SBIN')!;
    expect(history, hasLength(sbin.history.length));
    expect(history.last, closeTo(3 * sbin.history.last, 1e-6));
  });

  test('no holdings means no history and no allocation', () {
    final feed = manualFeed();
    final container = createContainer(InMemoryKeyValueStore(), feed);
    addTearDown(container.dispose);
    addTearDown(feed.dispose);

    expect(container.read(portfolioHistoryProvider), isEmpty);
    expect(container.read(allocationProvider), isEmpty);
  });

  test('allocation shares add up and are ordered by value', () async {
    final feed = manualFeed();
    final container = createContainer(InMemoryKeyValueStore(), feed);
    addTearDown(container.dispose);
    addTearDown(feed.dispose);

    await buy(container, 'SBIN', 3);
    await buy(container, 'ITC', 2);

    final slices = container.read(allocationProvider);
    expect(slices, hasLength(2));
    expect(slices.first.value >= slices.last.value, isTrue);
    expect(slices.first.fraction + slices.last.fraction, closeTo(1, 0.001));

    final summary = container.read(portfolioSummaryProvider);
    expect(slices.first.value + slices.last.value, summary.currentValue);
  });
}
