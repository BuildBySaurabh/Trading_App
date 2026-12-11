import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order.dart';

/// Receipt for an executed order. Pops `true` if the user wants order history.
class OrderConfirmationSheet extends StatelessWidget {
  const OrderConfirmationSheet({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final pnl = order.realisedPnl;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.6, end: 1),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: const Icon(
                Icons.check_circle,
                size: 56,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(height: 12),
            const Text('Order executed', style: AppTextStyles.title),
            const SizedBox(height: 4),
            Text(
              '${order.side.label} ${order.quantity} ${order.symbol}',
              style: AppTextStyles.caption.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 20),
            _row('Executed price', Formatters.inr(order.price)),
            _row('Order value', Formatters.inr(order.value)),
            if (pnl != null)
              _row(
                'Realised P&L',
                Formatters.inr(pnl, signed: true),
                color: AppColors.movement(pnl),
              ),
            _row('Time', Formatters.dateTime(order.timestamp)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Done'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('View order history'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.caption)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTextStyles.number.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
