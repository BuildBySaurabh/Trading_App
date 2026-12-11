import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../models/order.dart';

/// Small coloured label for Buy / Sell.
class SideTag extends StatelessWidget {
  const SideTag({super.key, required this.side});

  final OrderSide side;

  @override
  Widget build(BuildContext context) {
    final color =
        side == OrderSide.buy ? AppColors.accent : AppColors.sell;
    return Container(
      width: 46,
      padding: const EdgeInsets.symmetric(vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        side.label.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Order status. Every saved order has been executed.
class StatusTag extends StatelessWidget {
  const StatusTag({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, size: 14, color: AppColors.positive),
        const SizedBox(width: 4),
        Text(
          'Executed',
          style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
