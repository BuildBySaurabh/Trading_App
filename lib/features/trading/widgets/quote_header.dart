import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/market_provider.dart';
import '../../../shared/widgets/change_badge.dart';
import '../../../shared/widgets/tick_arrow.dart';

/// Large live LTP. The price itself is neutral: the arrow beside it is the last
/// tick, and the badge below is the change since the previous close.
class QuoteHeader extends ConsumerWidget {
  const QuoteHeader({
    super.key,
    required this.symbol,
    this.ltpKey = const Key('ticket-ltp'),
  });

  final String symbol;

  /// Lets two headers coexist in the widget tree with distinct keys.
  final Key ltpKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('LAST TRADED PRICE', style: AppTextStyles.label),
        const SizedBox(height: 6),
        Row(
          children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  Formatters.inr(quote.ltp),
                  key: ltpKey,
                  style: AppTextStyles.numberLarge,
                ),
              ),
            ),
            const SizedBox(width: 4),
            TickArrow(
              current: quote.ltp,
              previous: quote.previousPrice,
              size: 26,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChangeBadge(change: quote.change, percent: quote.changePercent),
            Text(
              Formatters.inr(quote.change, signed: true),
              style: AppTextStyles.number.copyWith(
                color: AppColors.movement(quote.change),
              ),
            ),
            const Text('vs previous close', style: AppTextStyles.caption),
          ],
        ),
      ],
    );
  }
}
