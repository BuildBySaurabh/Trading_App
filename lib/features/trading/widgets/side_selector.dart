import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../models/order.dart';

Color sideColor(OrderSide side) =>
    side == OrderSide.buy ? AppColors.accent : AppColors.sell;

/// Two-segment Buy / Sell switch.
class SideSelector extends StatelessWidget {
  const SideSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final OrderSide value;
  final ValueChanged<OrderSide> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          for (final side in OrderSide.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: side == value,
                child: GestureDetector(
                  key: Key('side-${side.name}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(side),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color:
                          side == value ? sideColor(side) : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      side.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: side == value
                            ? Colors.white
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
