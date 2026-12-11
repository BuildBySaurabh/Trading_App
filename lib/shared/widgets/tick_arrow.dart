import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Direction of the most recent price update, as a small arrow beside the
/// price. It is separate from the day's change, which is coloured against the
/// previous close. Keeps its width when there is no arrow so prices stay
/// aligned.
class TickArrow extends StatelessWidget {
  const TickArrow({
    super.key,
    required this.current,
    required this.previous,
    this.size = 18,
  });

  final Decimal current;
  final Decimal previous;
  final double size;

  @override
  Widget build(BuildContext context) {
    final direction = current.compareTo(previous);
    if (direction == 0) return SizedBox(width: size);
    final up = direction > 0;
    return Tooltip(
      message: up ? 'Last tick: up' : 'Last tick: down',
      child: Icon(
        up ? Icons.arrow_drop_up : Icons.arrow_drop_down,
        size: size,
        color: up ? AppColors.positive : AppColors.negative,
      ),
    );
  }
}
