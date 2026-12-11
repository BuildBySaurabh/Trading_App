import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/app/app.dart';
import 'package:trading_app/app/theme/app_colors.dart';
import 'package:trading_app/core/constants/stock_catalog.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/features/market/widgets/market_table.dart';
import 'package:trading_app/providers/market_provider.dart';
import 'package:trading_app/providers/storage_provider.dart';
import 'package:trading_app/services/market_data_service.dart';
import 'package:trading_app/services/storage_service.dart';
import 'package:trading_app/shared/widgets/stock_picker_sheet.dart';
import 'package:trading_app/shared/widgets/tick_arrow.dart';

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

  Future<void> searchAndPick(WidgetTester tester, String query, String symbol) async {
    await tester.tap(find.byKey(const Key('global-search')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(StockSearchList),
        matching: find.byType(TextField),
      ),
      query,
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(StockSearchList),
        matching: find.text(symbol),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('laptop height: the page scrolls and every stock is reachable',
      (tester) async {
    await pumpApp(tester, const Size(1366, 768));

    for (final stock in StockCatalog.all) {
      expect(find.text(stock.symbol), findsWidgets, reason: stock.symbol);
    }
    await tester.ensureVisible(find.text('AXISBANK'));
    await tester.pumpAndSettle();

    expect(tester.getBottomLeft(find.text('AXISBANK')).dy, lessThanOrEqualTo(768));
    expect(tester.takeException(), isNull);
  });

  testWidgets('tall desktop: the table scrolls on its own to the last stock',
      (tester) async {
    await pumpApp(tester, const Size(1440, 900));

    await tester.scrollUntilVisible(
      find.text('AXISBANK'),
      80,
      scrollable: find.descendant(
        of: find.byType(MarketTable),
        matching: find.byType(Scrollable),
      ),
    );

    expect(find.text('AXISBANK'), findsOneWidget);
    // The overview cards stay in place while the table scrolls.
    expect(find.text('NIFTY 50'), findsOneWidget);
  });

  testWidgets('choosing a stock updates the panel and the range selector works',
      (tester) async {
    await pumpApp(tester, const Size(1440, 900));

    await tester.tap(find.text('INFY'));
    await tester.pumpAndSettle();
    final shown = tester.widget<Text>(find.byKey(const Key('detail-ltp')));
    expect(shown.data, Formatters.inr(feed.quoteFor('INFY')!.ltp));

    await tester.tap(find.byKey(const Key('range-30')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last 30 updates'), findsOneWidget);

    await tester.tap(find.byKey(const Key('range-all')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Last ${feed.quoteFor('INFY')!.history.length} updates'),
      findsOneWidget,
    );
  });

  testWidgets('global search shows the stock in the detail panel',
      (tester) async {
    await pumpApp(tester, const Size(1440, 900));

    await searchAndPick(tester, 'infosys', 'INFY');

    final shown = tester.widget<Text>(find.byKey(const Key('detail-ltp')));
    expect(shown.data, Formatters.inr(feed.quoteFor('INFY')!.ltp));
  });

  testWidgets('global search opens the ticket when there is no detail panel',
      (tester) async {
    await pumpApp(tester, const Size(800, 1000));

    await searchAndPick(tester, 'tcs', 'TCS');

    expect(find.byKey(const Key('quantity-field')), findsOneWidget);
  });

  testWidgets('the price stays neutral whichever way it ticks',
      (tester) async {
    await pumpApp(tester, const Size(1440, 900));

    for (var i = 0; i < 6; i++) {
      feed.tick();
      await tester.pump();
      final shown = tester.widget<Text>(find.byKey(const Key('detail-ltp')));
      expect(shown.style?.color, AppColors.textPrimary);
    }
  });

  testWidgets('tick arrow points with the last update and hides when flat',
      (tester) async {
    Future<void> show(String current, String previous) => tester.pumpWidget(
          MaterialApp(
            home: TickArrow(current: d(current), previous: d(previous)),
          ),
        );

    await show('101', '100');
    expect(find.byIcon(Icons.arrow_drop_up), findsOneWidget);
    await show('99', '100');
    expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    await show('100', '100');
    expect(find.byType(Icon), findsNothing);
  });

  testWidgets('a phone held sideways keeps the bottom bar and every tab works',
      (tester) async {
    await pumpApp(tester, const Size(740, 360));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    for (final tab in ['Watchlists', 'Trade', 'Holdings', 'Market']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('phone market list scrolls so the last stock can be reached',
      (tester) async {
    await pumpApp(tester, const Size(360, 640));

    await tester.scrollUntilVisible(
      find.text('AXISBANK'),
      120,
      // The filter field contains a Scrollable of its own, so take the first
      // one, which is the list.
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );

    expect(find.text('AXISBANK'), findsOneWidget);
  });
}
