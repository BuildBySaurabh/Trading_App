import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/stock_catalog.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/holdings_provider.dart';
import '../../../shared/widgets/labeled_value.dart';

class HoldingTile extends ConsumerWidget {
  const HoldingTile({super.key, required this.symbol, required this.onTap});

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valuation = ref.watch(holdingValuationProvider(symbol));
    if (valuation == null) return const SizedBox.shrink();
    final stock = StockCatalog.find(symbol)!;
    final holding = valuation.holding;
    final color = AppColors.movement(valuation.pnl);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(symbol, style: AppTextStyles.symbol),
                      const SizedBox(height: 3),
                      Text(
                        stock.name,
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Formatters.inr(valuation.pnl, signed: true),
                      style: AppTextStyles.number.copyWith(color: color),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      Formatters.percent(valuation.pnlPercent),
                      style: AppTextStyles.caption.copyWith(color: color),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LabeledValue(
                    label: 'Qty',
                    value: '${holding.quantity}',
                  ),
                ),
                Expanded(
                  child: LabeledValue(
                    label: 'Avg price',
                    value: Formatters.number(holding.averagePrice),
                  ),
                ),
                Expanded(
                  child: LabeledValue(
                    label: 'LTP',
                    value: Formatters.number(valuation.ltp),
                    alignEnd: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: LabeledValue(
                    label: 'Invested',
                    value: Formatters.inr(holding.invested),
                  ),
                ),
                Expanded(
                  child: LabeledValue(
                    label: 'Current value',
                    value: Formatters.inr(valuation.currentValue),
                    alignEnd: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
