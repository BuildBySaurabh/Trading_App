import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/order.dart';
import 'order_tags.dart';

/// Orders as a table, for wide layouts.
class OrderTable extends StatelessWidget {
  const OrderTable({super.key, required this.orders});

  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const _HeaderRow(),
        const Divider(),
        for (var i = 0; i < orders.length; i++) ...[
          if (i > 0) const Divider(),
          _OrderRow(order: orders[i]),
        ],
      ],
    );
  }
}

Widget _cell(Widget child, int flex) => Expanded(flex: flex, child: child);

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    Widget text(String label, int flex, {bool end = false}) => _cell(
          Text(
            label,
            textAlign: end ? TextAlign.end : TextAlign.start,
            style: AppTextStyles.label,
          ),
          flex,
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          text('DATE & TIME', 4),
          text('STOCK', 3),
          text('TYPE', 2),
          text('QTY', 1, end: true),
          text('PRICE', 2, end: true),
          text('VALUE', 3, end: true),
          text('REALISED P&L', 3, end: true),
          text('STATUS', 3, end: true),
        ],
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final pnl = order.realisedPnl;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          _cell(
            Text(Formatters.dateTime(order.timestamp), style: AppTextStyles.caption),
            4,
          ),
          _cell(Text(order.symbol, style: AppTextStyles.symbol), 3),
          _cell(
            Align(
              alignment: Alignment.centerLeft,
              child: SideTag(side: order.side),
            ),
            2,
          ),
          _cell(
            Text(
              '${order.quantity}',
              textAlign: TextAlign.end,
              style: AppTextStyles.number,
            ),
            1,
          ),
          _cell(
            Text(
              Formatters.number(order.price),
              textAlign: TextAlign.end,
              style: AppTextStyles.number,
            ),
            2,
          ),
          _cell(
            Text(
              Formatters.inr(order.value),
              textAlign: TextAlign.end,
              style: AppTextStyles.number,
            ),
            3,
          ),
          _cell(
            Text(
              pnl == null ? '–' : Formatters.inr(pnl, signed: true),
              textAlign: TextAlign.end,
              style: AppTextStyles.number.copyWith(
                color: pnl == null
                    ? AppColors.textSecondary
                    : AppColors.movement(pnl),
              ),
            ),
            3,
          ),
          _cell(
            const Align(alignment: Alignment.centerRight, child: StatusTag()),
            3,
          ),
        ],
      ),
    );
  }
}
