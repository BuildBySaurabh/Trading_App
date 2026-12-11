import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/holdings_provider.dart';
import '../../../providers/trading_provider.dart';
import '../../../shared/widgets/labeled_value.dart';
import '../../../shared/widgets/panel.dart';
import '../../../shared/widgets/sparkline.dart';

/// Portfolio totals taken from the holdings and the shared market feed.
class PortfolioSummaryCard extends ConsumerWidget {
  const PortfolioSummaryCard({super.key, this.wide = false});

  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(portfolioSummaryProvider);
    final cash = ref.watch(accountProvider.select((a) => a.cash));
    final history = ref.watch(portfolioHistoryProvider);
    final pnlColor = AppColors.movement(summary.pnl);
    final trendUp = history.length < 2 || history.last >= history.first;

    final headline = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CURRENT VALUE', style: AppTextStyles.label),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            Formatters.inr(summary.currentValue),
            style: AppTextStyles.numberLarge.copyWith(fontSize: wide ? 30 : 26),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${Formatters.inr(summary.pnl, signed: true)} '
          '(${Formatters.percent(summary.pnlPercent)}) total P&L',
          key: const Key('total-pnl'),
          style: AppTextStyles.number.copyWith(color: pnlColor),
        ),
        if (history.length >= 2) ...[
          const SizedBox(height: 14),
          SparkLine(
            points: history,
            color: trendUp ? AppColors.positive : AppColors.negative,
            height: wide ? 90 : 56,
            fill: true,
          ),
          const SizedBox(height: 4),
          Text(
            'Current holdings over the last ${history.length} updates',
            style: AppTextStyles.caption,
          ),
        ],
      ],
    );

    final stats = [
      LabeledValue(label: 'Invested', value: Formatters.inr(summary.invested)),
      LabeledValue(label: 'Cash', value: Formatters.inr(cash)),
      LabeledValue(
        label: 'Account value',
        value: Formatters.inr(cash + summary.currentValue),
      ),
      LabeledValue(
        label: 'Return',
        value: Formatters.percent(summary.pnlPercent),
        color: pnlColor,
      ),
    ];

    if (wide) {
      return Panel(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: headline),
            const SizedBox(width: 32),
            Expanded(
              flex: 2,
              child: Wrap(
                spacing: 32,
                runSpacing: 20,
                children: [
                  for (final stat in stats) SizedBox(width: 150, child: stat),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          headline,
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: Divider(),
          ),
          Row(
            children: [
              Expanded(child: stats[0]),
              Expanded(child: stats[1]),
              Expanded(
                child: LabeledValue(
                  label: 'Account value',
                  value: Formatters.inr(cash + summary.currentValue),
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
