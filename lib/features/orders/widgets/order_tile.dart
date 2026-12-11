import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order.dart';
import 'order_tags.dart';

/// One order as a list entry, for narrow layouts.
class OrderTile extends StatelessWidget {
  const OrderTile({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final pnl = order.realisedPnl;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SideTag(side: order.side),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.symbol, style: AppTextStyles.symbol),
                const SizedBox(height: 3),
                Text(
                  '${order.quantity} × ${Formatters.inr(order.price)}',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 3),
                Text(
                  Formatters.dateTime(order.timestamp),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Formatters.inr(order.value), style: AppTextStyles.number),
              const SizedBox(height: 3),
              const StatusTag(),
              if (pnl != null) ...[
                const SizedBox(height: 3),
                Text(
                  'P&L ${Formatters.inr(pnl, signed: true)}',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.movement(pnl),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
