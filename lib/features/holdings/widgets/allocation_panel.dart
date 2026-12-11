import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../providers/holdings_provider.dart';
import '../../../shared/widgets/panel.dart';

/// Each holding's share of the portfolio's current value.
class AllocationPanel extends ConsumerWidget {
  const AllocationPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slices = ref.watch(allocationProvider);
    if (slices.isEmpty) return const SizedBox.shrink();
    Color colorOf(int i) => AppColors.series[i % AppColors.series.length];

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('ALLOCATION BY CURRENT VALUE', style: AppTextStyles.label),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  for (var i = 0; i < slices.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: math.max(1, (slices[i].fraction * 1000).round()),
                      child: ColoredBox(color: colorOf(i)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 18,
            runSpacing: 6,
            children: [
              for (var i = 0; i < slices.length; i++)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: colorOf(i),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${slices[i].symbol} '
                      '${(slices[i].fraction * 100).toStringAsFixed(1)}%',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
