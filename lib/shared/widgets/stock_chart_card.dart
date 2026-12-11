import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../providers/market_provider.dart';
import '../../providers/settings_provider.dart';
import 'labeled_value.dart';
import 'price_chart.dart';

/// Price chart with a range selector and range statistics.
///
/// The feed keeps only its latest updates in memory, so the ranges are numbers
/// of updates (30, 60 or all) rather than hours or days. The caption translates
/// the count into an approximate duration at the current feed rate.
class StockChartCard extends ConsumerStatefulWidget {
  const StockChartCard({super.key, required this.symbol, this.height = 180});

  final String symbol;
  final double height;

  @override
  ConsumerState<StockChartCard> createState() => _StockChartCardState();
}

class _StockChartCardState extends ConsumerState<StockChartCard> {
  /// Null means every retained update.
  int? _range = 60;

  static const List<int?> _options = [30, 60, null];

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(quoteProvider(widget.symbol)).history;
    final rate = ref.watch(settingsProvider.select((s) => s.updatesPerSecond));
    final limit = _range;
    final points = limit != null && history.length > limit
        ? history.sublist(history.length - limit)
        : history;

    var rangeHigh = '–';
    var rangeLow = '–';
    var rangeChange = '–';
    var changeColor = AppColors.textPrimary;
    if (points.length >= 2) {
      rangeHigh = Formatters.fromDouble(points.reduce((a, b) => a > b ? a : b));
      rangeLow = Formatters.fromDouble(points.reduce((a, b) => a < b ? a : b));
      final difference = points.last - points.first;
      final amount = Decimal.parse(difference.toStringAsFixed(2));
      final percent =
          Decimal.parse((difference / points.first * 100).toStringAsFixed(2));
      rangeChange = Formatters.change(amount, percent);
      changeColor = AppColors.movement(amount);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final option in _options)
              ChoiceChip(
                key: Key('range-${option ?? 'all'}'),
                label: Text(option == null ? 'All' : '$option'),
                showCheckmark: false,
                selected: option == _range,
                selectedColor: AppColors.accent.withValues(alpha: 0.2),
                onSelected: (_) => setState(() => _range = option),
              ),
          ],
        ),
        const SizedBox(height: 12),
        PriceChart(
          symbol: widget.symbol,
          height: widget.height,
          fill: true,
          showAxis: true,
          maxPoints: limit,
        ),
        const SizedBox(height: 8),
        Text(
          'Last ${points.length} updates · ${_duration(points.length / rate)}'
          ' · simulated',
          style: AppTextStyles.caption,
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: LabeledValue(label: 'Range high', value: rangeHigh)),
            Expanded(child: LabeledValue(label: 'Range low', value: rangeLow)),
            Expanded(
              flex: 2,
              child: LabeledValue(
                label: 'Range change',
                value: rangeChange,
                color: changeColor,
                alignEnd: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  static String _duration(double seconds) => seconds < 90
      ? 'about ${seconds.round()} sec'
      : 'about ${(seconds / 60).toStringAsFixed(1)} min';
}
