import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/holdings_provider.dart';
import '../../providers/market_provider.dart';
import 'labeled_value.dart';

/// Key figures for one stock, all taken from the live feed and the account.
class StockStats extends ConsumerWidget {
  const StockStats({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final valuation = ref.watch(holdingValuationProvider(symbol));
    final holding = valuation?.holding;

    final items = <Widget>[
      LabeledValue(
        label: 'Previous close',
        value: Formatters.inr(quote.previousClose),
      ),
      LabeledValue(
        label: 'Day change',
        value: Formatters.change(quote.change, quote.changePercent),
        color: AppColors.movement(quote.change),
      ),
      LabeledValue(
        label: 'You hold',
        value: holding == null ? 'None' : '${holding.quantity} shares',
      ),
      LabeledValue(
        label: 'Average price',
        value: holding == null ? '–' : Formatters.inr(holding.averagePrice),
      ),
      LabeledValue(
        label: 'Position value',
        value: valuation == null ? '–' : Formatters.inr(valuation.currentValue),
      ),
      LabeledValue(
        label: 'Unrealised P&L',
        value: valuation == null
            ? '–'
            : '${Formatters.inr(valuation.pnl, signed: true)} '
                '(${Formatters.percent(valuation.pnlPercent)})',
        color: valuation == null ? null : AppColors.movement(valuation.pnl),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 16) / 2;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final item in items) SizedBox(width: itemWidth, child: item),
          ],
        );
      },
    );
  }
}
