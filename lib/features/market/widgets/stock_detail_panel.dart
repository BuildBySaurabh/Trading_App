import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/stock_catalog.dart';
import '../../../models/order.dart';
import '../../../providers/trading_provider.dart';
import '../../../shared/widgets/panel.dart';
import '../../../shared/widgets/stock_chart_card.dart';
import '../../../shared/widgets/stock_stats.dart';
import '../../trading/widgets/quote_header.dart';

/// Detail of the selected stock beside the market table. Buy and Sell open the
/// trading ticket for it.
///
/// With [scrollable] the content scrolls inside the height it is given;
/// without it the panel takes its full height.
class StockDetailPanel extends ConsumerWidget {
  const StockDetailPanel({
    super.key,
    required this.symbol,
    required this.onTrade,
    this.scrollable = true,
  });

  final String symbol;
  final void Function(OrderSide side) onTrade;
  final bool scrollable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = StockCatalog.find(symbol)!;
    final owned = ref.watch(accountProvider.select((a) => a.quantityOf(symbol)));

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(stock.symbol, style: AppTextStyles.title),
        const SizedBox(height: 2),
        Text(stock.name, style: AppTextStyles.caption),
        const SizedBox(height: 18),
        QuoteHeader(symbol: symbol, ltpKey: const Key('detail-ltp')),
        const SizedBox(height: 18),
        StockChartCard(symbol: symbol, height: 170),
        const SizedBox(height: 20),
        const Divider(),
        const SizedBox(height: 20),
        StockStats(symbol: symbol),
      ],
    );

    // Buy and Sell stay in view; only the details above them scroll.
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: FilledButton(
                key: const Key('detail-buy'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 52),
                ),
                onPressed: () => onTrade(OrderSide.buy),
                child: const Text('Buy'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                key: const Key('detail-sell'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.sell,
                  minimumSize: const Size(64, 52),
                ),
                onPressed: owned > 0 ? () => onTrade(OrderSide.sell) : null,
                child: const Text('Sell'),
              ),
            ),
          ],
        ),
        if (owned == 0) ...[
          const SizedBox(height: 8),
          const Text(
            'Sell is available once you hold this stock.',
            textAlign: TextAlign.center,
            style: AppTextStyles.caption,
          ),
        ],
      ],
    );

    return Panel(
      padding: const EdgeInsets.all(20),
      child: scrollable
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: SingleChildScrollView(child: details)),
                const SizedBox(height: 16),
                actions,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [details, const SizedBox(height: 20), actions],
            ),
    );
  }
}
