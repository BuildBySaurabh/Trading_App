import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/stock_catalog.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/holdings_provider.dart';

/// Holdings as a table. Every figure comes from the holding and the shared
/// market feed.
class HoldingTable extends StatelessWidget {
  const HoldingTable({super.key, required this.symbols, required this.onTap});

  final List<String> symbols;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _HeaderRow(),
        const Divider(),
        for (var i = 0; i < symbols.length; i++) ...[
          if (i > 0) const Divider(),
          _HoldingRow(
            key: ValueKey(symbols[i]),
            symbol: symbols[i],
            onTap: () => onTap(symbols[i]),
          ),
        ],
      ],
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, int flex, {bool end = true}) => Expanded(
          flex: flex,
          child: Text(
            text,
            textAlign: end ? TextAlign.end : TextAlign.start,
            style: AppTextStyles.label,
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          cell('STOCK', 4, end: false),
          cell('QTY', 1),
          cell('AVG PRICE', 2),
          cell('LTP', 2),
          cell('INVESTED', 2),
          cell('CURRENT VALUE', 2),
          cell('P&L', 2),
        ],
      ),
    );
  }
}

class _HoldingRow extends ConsumerWidget {
  const _HoldingRow({super.key, required this.symbol, required this.onTap});

  final String symbol;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final valuation = ref.watch(holdingValuationProvider(symbol));
    if (valuation == null) return const SizedBox.shrink();
    final stock = StockCatalog.find(symbol)!;
    final holding = valuation.holding;
    final color = AppColors.movement(valuation.pnl);

    Widget number(String text, int flex, {Color? color}) => Expanded(
          flex: flex,
          child: Text(
            text,
            textAlign: TextAlign.end,
            style: AppTextStyles.number.copyWith(color: color),
          ),
        );

    return InkWell(
      onTap: onTap,
      hoverColor: AppColors.hover,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Expanded(
              flex: 4,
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
            number('${holding.quantity}', 1),
            number(Formatters.number(holding.averagePrice), 2),
            number(Formatters.number(valuation.ltp), 2),
            number(Formatters.inr(holding.invested), 2),
            number(Formatters.inr(valuation.currentValue), 2),
            Expanded(
              flex: 2,
              child: Column(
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
            ),
          ],
        ),
      ),
    );
  }
}
