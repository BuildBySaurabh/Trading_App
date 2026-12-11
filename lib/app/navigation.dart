import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/responsive.dart';
import '../models/order.dart';
import '../providers/settings_provider.dart';
import 'router.dart';

/// Opens the trading screen for a stock. On wide layouts the Trade tab keeps
/// the sidebar visible; on narrow ones the ticket opens as its own page.
void openStock(
  BuildContext context,
  String symbol, {
  OrderSide side = OrderSide.buy,
}) {
  if (Breakpoints.isWideNav(context)) {
    ProviderScope.containerOf(context, listen: false)
        .read(settingsProvider.notifier)
        .setTradeSymbol(symbol);
    context.go(Routes.tradeFor(symbol, side: side));
  } else {
    context.push(Routes.stock(symbol, side: side));
  }
}

void openOrders(BuildContext context) {
  if (Breakpoints.isWideNav(context)) {
    context.go(Routes.orders);
  } else {
    context.push(Routes.orderHistory);
  }
}
