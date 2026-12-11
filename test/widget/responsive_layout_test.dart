import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/constants/stock_catalog.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/models/holding.dart';
import 'package:trading_app/models/portfolio.dart';
import 'package:trading_app/providers/market_provider.dart';
import 'package:trading_app/providers/storage_provider.dart';
import 'package:trading_app/services/market_data_service.dart';
import 'package:trading_app/services/storage_service.dart';

import '../support/test_helpers.dart';

void main() {
  late InMemoryKeyValueStore store;
  late MarketDataService feed;

  setUp(() {
    store = InMemoryKeyValueStore();
    feed = manualFeed();
  });

  tearDown(() => feed.dispose());

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storageProvider.overrideWithValue(StorageService(store)),
          marketServiceProvider.overrideWithValue(feed),
        ],
        child: const TradingApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  const desktop = Size(1440, 900);
  const tablet = Size(800, 1000);
  const phone = Size(360, 740);

  testWidgets('desktop shows sidebar, indices, table and detail panel',
      (tester) async {
    await pumpApp(tester, desktop);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('NIFTY 50'), findsOneWidget);
    expect(find.text('SENSEX'), findsOneWidget);
    expect(find.text('SIMULATED'), findsNWidgets(2));
    expect(find.byKey(const Key('detail-ltp')), findsOneWidget);
    for (final stock in StockCatalog.all) {
      expect(find.text(stock.symbol), findsWidgets);
    }
  });

  testWidgets('selecting a table row switches the detail panel',
      (tester) async {
    await pumpApp(tester, desktop);

    await tester.tap(find.text('TCS'));
    await tester.pumpAndSettle();

    final shown = tester.widget<Text>(find.byKey(const Key('detail-ltp')));
    expect(shown.data, Formatters.inr(feed.quoteFor('TCS')!.ltp));
  });

  testWidgets('buying from the detail panel executes in the Trade tab',
      (tester) async {
    await pumpApp(tester, desktop);

    await tester.tap(find.byKey(const Key('detail-buy')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('quantity-field')), '4');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('place-order')));
    await tester.tap(find.byKey(const Key('place-order')));
    await tester.pumpAndSettle();

    expect(find.text('Order executed'), findsOneWidget);
    expect(StorageService(store).loadAccount().quantityOf('RELIANCE'), 4);
  });

  testWidgets('desktop holdings table is built from stored holdings',
      (tester) async {
    await StorageService(store).saveAccount(
      Account(
        cash: d('99000'),
        holdings: {
          'SBIN': Holding(symbol: 'SBIN', quantity: 10, invested: d('1000')),
        },
      ),
    );
    await pumpApp(tester, desktop);

    await tester.tap(find.text('Holdings'));
    await tester.pumpAndSettle();

    expect(find.text('CURRENT VALUE'), findsWidgets);
    expect(find.text('ALLOCATION BY CURRENT VALUE'), findsOneWidget);
    expect(find.text('SBIN'), findsOneWidget);
    expect(find.byKey(const Key('total-pnl')), findsOneWidget);
  });

  testWidgets('desktop sidebar reaches the Orders page', (tester) async {
    await pumpApp(tester, desktop);

    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();

    expect(find.text('No orders yet'), findsOneWidget);
  });

  testWidgets('desktop watchlists page lists watchlists and their stocks',
      (tester) async {
    await pumpApp(tester, desktop);

    await tester.tap(find.text('Watchlists'));
    await tester.pumpAndSettle();

    expect(find.text('YOUR WATCHLISTS'), findsOneWidget);
    expect(find.text('My Watchlist'), findsWidgets);
    expect(find.text('5 stocks'), findsOneWidget);
  });

  testWidgets('tablet uses a rail and a table without the detail panel',
      (tester) async {
    await pumpApp(tester, tablet);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byKey(const Key('detail-ltp')), findsNothing);

    await tester.tap(find.text('TCS'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('quantity-field')), findsOneWidget);
  });

  testWidgets('phone layout renders every tab without layout errors',
      (tester) async {
    await pumpApp(tester, phone);

    expect(find.byType(NavigationBar), findsOneWidget);
    for (final tab in ['Watchlists', 'Trade', 'Holdings', 'Market']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
