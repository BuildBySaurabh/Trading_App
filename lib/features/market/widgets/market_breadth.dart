import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../providers/market_provider.dart';
import '../../../shared/widgets/panel.dart';

/// How many stocks are up or down against their previous close.
class MarketBreadth extends ConsumerWidget {
  const MarketBreadth({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(
      marketProvider.select(
        (m) => (
          up: m.values.where((q) => q.isUp).length,
          total: m.length,
        ),
      ),
    );
    final down = counts.total - counts.up;
    return Panel(
      padding: const EdgeInsets.all(14),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('MARKET BREADTH', style: AppTextStyles.label),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${counts.up} advancing',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.positive,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    '$down declining',
                    textAlign: TextAlign.end,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.negative,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: TweenAnimationBuilder<double>(
                tween: Tween(
                  end: counts.total == 0 ? 0.0 : counts.up / counts.total,
                ),
                duration: const Duration(milliseconds: 300),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 5,
                  color: AppColors.positive,
                  backgroundColor: AppColors.negative,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
