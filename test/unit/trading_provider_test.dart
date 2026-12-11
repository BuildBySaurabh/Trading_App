import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/errors/app_exceptions.dart';
import 'package:trading_app/models/order.dart';
import 'package:trading_app/providers/trading_provider.dart';
import 'package:trading_app/services/storage_service.dart';

import '../support/test_helpers.dart';

void main() {
  test('orders execute at the latest LTP at submission time', () async {
    final feed = manualFeed();
    final container = createContainer(InMemoryKeyValueStore(), feed);
    addTearDown(container.dispose);
    addTearDown(feed.dispose);

    container.read(accountProvider);
    for (var i = 0; i < 20; i++) {
      feed.tick();
    }
    final latest = feed.quoteFor('TCS')!.ltp;

    final order = await container.read(accountProvider.notifier).placeOrder(
          orderId: 'o1',
          symbol: 'TCS',
          side: OrderSide.buy,
          quantity: 2,
        );

    expect(order.price, latest);
  });

  test('a second submission while one is in flight is refused', () async {
    final feed = manualFeed();
    final container = createContainer(InMemoryKeyValueStore(), feed);
    addTearDown(container.dispose);
    addTearDown(feed.dispose);
    final notifier = container.read(accountProvider.notifier);

    Future<Order> submit(String id) => notifier.placeOrder(
          orderId: id,
          symbol: 'ITC',
          side: OrderSide.buy,
          quantity: 1,
        );

    final first = submit('a');
    final second = submit('b');

    await expectLater(
      second,
      throwsA(
        isA<TradeException>().having(
          (e) => e.error,
          'error',
          TradeError.submissionInProgress,
        ),
      ),
    );
    await first;
    expect(container.read(accountProvider).orders, hasLength(1));
  });
}
