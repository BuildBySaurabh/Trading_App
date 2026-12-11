import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:trading_app/models/app_settings.dart';
import 'package:trading_app/models/order.dart';
import 'package:trading_app/providers/settings_provider.dart';
import 'package:trading_app/providers/trading_provider.dart';
import 'package:trading_app/providers/watchlist_provider.dart';
import 'package:trading_app/services/storage_service.dart';

import '../support/test_helpers.dart';

void main() {
  Future<void> useApp(KeyValueStore store) async {
    final feed = manualFeed();
    final app = createContainer(store, feed);
    await app.read(accountProvider.notifier).placeOrder(
          orderId: 'o1',
          symbol: 'SBIN',
          side: OrderSide.buy,
          quantity: 3,
        );
    app.read(watchlistsProvider.notifier).create('Banks');
    final id = app.read(selectedWatchlistProvider)!.id;
    app.read(watchlistsProvider.notifier).addSymbol(id, 'AXISBANK');
    app.read(settingsProvider.notifier).sortHoldings(HoldingSort.name);
    app.dispose();
    feed.dispose();
  }

  void expectRestored(KeyValueStore store) {
    final storage = StorageService(store);
    final account = storage.loadAccount();
    expect(account.holdings['SBIN']!.quantity, 3);
    expect(account.orders.single.id, 'o1');
    expect(account.cash + account.holdings['SBIN']!.invested, d('100000'));
    expect(storage.loadWatchlists()!.last.name, 'Banks');
    expect(storage.loadWatchlists()!.last.symbols, ['AXISBANK']);
    expect(storage.loadSettings().holdingSort, HoldingSort.name);
    expect(storage.warnings, isEmpty);
  }

  test('state is restored by a new app instance', () async {
    final store = InMemoryKeyValueStore();
    await useApp(store);
    expectRestored(store);
  });

  test('state survives closing and reopening the Hive box', () async {
    final directory = await Directory.systemTemp.createTemp('trading_test');
    Hive.init(directory.path);
    var box = await Hive.openBox<String>('state');
    await useApp(HiveKeyValueStore(box));
    await box.flush();
    await Hive.close();

    box = await Hive.openBox<String>('state');
    expectRestored(HiveKeyValueStore(box));
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('unreadable data falls back safely and is kept for recovery', () {
    final store = InMemoryKeyValueStore()
      ..data[StorageService.accountKey] = '{not json';
    final storage = StorageService(store);

    expect(storage.loadAccount().cash, d('100000'));
    expect(storage.warnings, hasLength(1));
    expect(store.data['account_corrupt'], '{not json');
  });
}
