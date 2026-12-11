import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/stock_catalog.dart';
import '../features/holdings/screens/holdings_screen.dart';
import '../features/market/screens/market_screen.dart';
import '../features/orders/screens/orders_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/trading/screens/stock_trade_screen.dart';
import '../features/trading/screens/trade_screen.dart';
import '../features/watchlist/screens/watchlist_screen.dart';
import '../models/order.dart';
import '../shared/widgets/empty_state.dart';

abstract final class Routes {
  static const String market = '/market';
  static const String watchlists = '/watchlists';
  static const String trade = '/trade';
  static const String holdings = '/holdings';

  /// Orders tab, shown inside the shell on wide layouts.
  static const String orders = '/orders';

  /// Order history as a standalone page, used on narrow layouts.
  static const String orderHistory = '/history';
  static const String settings = '/settings';

  /// Ticket as a standalone page (narrow layouts).
  static String stock(String symbol, {OrderSide side = OrderSide.buy}) =>
      '/stock/$symbol?side=${side.name}';

  /// Trade tab preselected with a stock (wide layouts).
  static String tradeFor(String symbol, {OrderSide side = OrderSide.buy}) =>
      '$trade?symbol=$symbol&side=${side.name}';
}

OrderSide _sideFrom(GoRouterState state) =>
    state.uri.queryParameters['side'] == OrderSide.sell.name
        ? OrderSide.sell
        : OrderSide.buy;

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 160),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(
      opacity: CurveTween(curve: Curves.easeOut).animate(animation),
      child: child,
    ),
  );
}

GoRouter createRouter() {
  StatefulShellBranch branch(
    String path,
    Widget Function(GoRouterState state) build,
  ) =>
      StatefulShellBranch(
        routes: [
          GoRoute(path: path, builder: (context, state) => build(state)),
        ],
      );

  return GoRouter(
    initialLocation: Routes.market,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          branch(Routes.market, (_) => const MarketScreen()),
          branch(Routes.watchlists, (_) => const WatchlistScreen()),
          branch(Routes.trade, (state) {
            final symbol = state.uri.queryParameters['symbol'];
            return TradeScreen(
              symbol: symbol != null && StockCatalog.contains(symbol)
                  ? symbol
                  : null,
              side: _sideFrom(state),
            );
          }),
          branch(Routes.holdings, (_) => const HoldingsScreen()),
          branch(Routes.orders, (_) => const OrdersScreen()),
        ],
      ),
      GoRoute(
        path: '/stock/:symbol',
        pageBuilder: (context, state) {
          final symbol = state.pathParameters['symbol'] ?? '';
          return _fade(
            state,
            StockCatalog.contains(symbol)
                ? StockTradeScreen(symbol: symbol, side: _sideFrom(state))
                : const _NotFoundScreen(),
          );
        },
      ),
      GoRoute(
        path: Routes.orderHistory,
        pageBuilder: (context, state) => _fade(state, const OrdersScreen()),
      ),
      GoRoute(
        path: Routes.settings,
        pageBuilder: (context, state) =>
            _fade(state, const SettingsScreen()),
      ),
    ],
    errorBuilder: (context, state) => const _NotFoundScreen(),
  );
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyState(
        icon: Icons.error_outline,
        title: 'Page not found',
        message: 'That screen or stock does not exist.',
        actionLabel: 'Go to Market',
        onAction: () => context.go(Routes.market),
      ),
    );
  }
}
