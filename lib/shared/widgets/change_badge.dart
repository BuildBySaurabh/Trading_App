import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';

/// Percentage change pill with a direction arrow.
class ChangeBadge extends StatelessWidget {
  const ChangeBadge({super.key, required this.change, required this.percent});

  final Decimal change;
  final Decimal percent;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.movement(change);
    final icon = change > Decimal.zero
        ? Icons.arrow_drop_up
        : change < Decimal.zero
            ? Icons.arrow_drop_down
            : Icons.remove;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 3, 8, 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          Text(
            Formatters.percent(percent),
            style: AppTextStyles.number.copyWith(fontSize: 13, color: color),
          ),
        ],
      ),
    );
  }
}
