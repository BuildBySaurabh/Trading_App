import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/providers/market_provider.dart';
import 'package:trading_app/providers/storage_provider.dart';
import 'package:trading_app/services/market_data_service.dart';
import 'package:trading_app/services/storage_service.dart';

import 'support/test_helpers.dart';

void main() {
  late InMemoryKeyValueStore store;
  late MarketDataService feed;

  setUp(() {
    store = InMemoryKeyValueStore();
    feed = manualFeed();
  });

  tearDown(() => feed.dispose());

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(600, 1300);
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

  Future<void> openReliance(WidgetTester tester) async {
    await tester.tap(find.text('RELIANCE'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, String quantity) async {
    await tester.enterText(find.byKey(const Key('quantity-field')), quantity);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('place-order')));
    await tester.tap(find.byKey(const Key('place-order')));
    await tester.pumpAndSettle();
  }

  testWidgets('market screen shows the stocks and four tabs', (tester) async {
    await pumpApp(tester);

    for (final label in ['Watchlists', 'Trade', 'Holdings', 'RELIANCE']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('ticket price follows the shared feed', (tester) async {
    await pumpApp(tester);
    await openReliance(tester);

    feed.tick();
    await tester.pumpAndSettle();

    final shown = tester.widget<Text>(find.byKey(const Key('ticket-ltp')));
    expect(shown.data, Formatters.inr(feed.quoteFor('RELIANCE')!.ltp));
  });

  testWidgets('buying from the ticket confirms and persists', (tester) async {
    await pumpApp(tester);
    await openReliance(tester);

    await submit(tester, '5');

    expect(find.text('Order executed'), findsOneWidget);
    expect(StorageService(store).loadAccount().quantityOf('RELIANCE'), 5);
  });

  testWidgets('invalid quantity and low balance are explained',
      (tester) async {
    await pumpApp(tester);
    await openReliance(tester);

    await submit(tester, '1.5');
    expect(find.byKey(const Key('order-problem')), findsOneWidget);
    expect(find.text('Order executed'), findsNothing);

    await submit(tester, '1000');
    expect(find.textContaining('Insufficient balance'), findsWidgets);
    expect(StorageService(store).loadAccount().orders, isEmpty);
  });

  testWidgets('holdings has a meaningful empty state', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Holdings'));
    await tester.pumpAndSettle();

    expect(find.text('No holdings yet'), findsOneWidget);
  });

  testWidgets('a watchlist can be created from the UI', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Watchlists'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('New watchlist'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'Banks',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Banks'), findsOneWidget);
    expect(find.text('This watchlist is empty'), findsOneWidget);
  });
}
