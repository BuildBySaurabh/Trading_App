import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/navigation.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/stock_catalog.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/order.dart';
import '../../../providers/settings_provider.dart';
import '../../../shared/widgets/content_width.dart';
import '../../../shared/widgets/page_scaffold.dart';
import '../../../shared/widgets/stock_picker_sheet.dart';
import '../widgets/trade_ticket.dart';

/// The Trade tab: pick any stock and place an order.
///
/// [symbol] and [side] come from the address when another screen sends the
/// user here with a stock already chosen. Otherwise the last stock used is
/// shown.
class TradeScreen extends ConsumerWidget {
  const TradeScreen({super.key, this.symbol, this.side = OrderSide.buy});

  final String? symbol;
  final OrderSide side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(settingsProvider.select((s) => s.tradeSymbol));
    final stock = StockCatalog.find(symbol ?? saved) ?? StockCatalog.all.first;

    Future<void> change() async {
      final picked = await pickStock(context);
      if (picked == null || !context.mounted) return;
      ref.read(settingsProvider.notifier).setTradeSymbol(picked);
      // Keep the address in step so the choice is not overridden.
      context.go(Routes.tradeFor(picked));
    }

    final wide = Breakpoints.isWideNav(context);
    return PageScaffold(
      title: 'Trade',
      subtitle: 'Market orders execute at the latest simulated price',
      appBarOnlyActions: [
        IconButton(
          tooltip: 'Order history',
          icon: const Icon(Icons.receipt_long_outlined),
          onPressed: () => openOrders(context),
        ),
      ],
      body: _frame(
        wide: wide,
        child: TradeTicket(
          // A new stock or side starts with a clean form.
          key: ValueKey('${stock.symbol}-${side.name}'),
          symbol: stock.symbol,
          initialSide: side,
          header: Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: const Key('stock-selector'),
              title: Text(stock.symbol, style: AppTextStyles.symbol),
              subtitle: Text(stock.name, style: AppTextStyles.caption),
              trailing: const Icon(Icons.unfold_more),
              onTap: change,
            ),
          ),
        ),
      ),
    );
  }

  Widget _frame({required bool wide, required Widget child}) =>
      wide ? child : ContentWidth(child: child);
}
