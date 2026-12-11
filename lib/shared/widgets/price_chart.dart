import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../providers/market_provider.dart';
import 'sparkline.dart';

/// Chart of one stock's recent simulated updates, from the shared feed.
///
/// The line is green or red by the day's direction (against the previous
/// close). [maxPoints] limits it to the latest updates.
class PriceChart extends ConsumerWidget {
  const PriceChart({
    super.key,
    required this.symbol,
    this.width = double.infinity,
    this.height = 28,
    this.fill = false,
    this.showAxis = false,
    this.maxPoints,
  });

  final String symbol;
  final double width;
  final double height;
  final bool fill;
  final bool showAxis;
  final int? maxPoints;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final history = quote.history;
    final limit = maxPoints;
    final points = limit != null && history.length > limit
        ? history.sublist(history.length - limit)
        : history;
    return SparkLine(
      points: points,
      color: quote.isUp ? AppColors.positive : AppColors.negative,
      width: width,
      height: height,
      fill: fill,
      showAxis: showAxis,
    );
  }
}
