import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/index_provider.dart';
import '../../../shared/widgets/panel.dart';
import '../../../shared/widgets/sparkline.dart';

/// One simulated market index, calculated from the live feed.
class IndexCard extends ConsumerWidget {
  const IndexCard({super.key, required this.indexPosition});

  /// 0 for NIFTY 50, 1 for SENSEX.
  final int indexPosition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(
      marketIndicesProvider.select((list) => list[indexPosition]),
    );
    final color = AppColors.movement(index.change);
    final up = index.change >= Decimal.zero;

    return Panel(
      padding: const EdgeInsets.all(14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showChart = constraints.maxWidth >= 230;
          return Align(
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              index.name,
                              style: AppTextStyles.label,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const _SimulatedTag(),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Formatters.number(index.levelDecimal),
                          style: AppTextStyles.numberLarge.copyWith(
                            fontSize: 22,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Formatters.change(index.change, index.changePercent),
                          style: AppTextStyles.caption.copyWith(color: color),
                        ),
                      ),
                    ],
                  ),
                ),
                if (showChart) ...[
                  const SizedBox(width: 12),
                  SparkLine(
                    points: index.history,
                    color: up ? AppColors.positive : AppColors.negative,
                    width: 110,
                    height: 44,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SimulatedTag extends StatelessWidget {
  const _SimulatedTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.border),
      ),
      child: const Text(
        'SIMULATED',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
