import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../providers/market_provider.dart';
import 'tick_arrow.dart';

/// LTP and the day's change for one stock. Only this widget rebuilds on its
/// ticks.
///
/// The price is neutral. The arrow beside it is the last tick. The line below
/// is coloured by the change against the previous close.
class LivePrice extends ConsumerWidget {
  const LivePrice({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    return SizedBox(
      width: 128,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              TickArrow(
                current: quote.ltp,
                previous: quote.previousPrice,
                size: 16,
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Formatters.number(quote.ltp),
                    style: AppTextStyles.number,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Formatters.change(quote.change, quote.changePercent),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.movement(quote.change),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
