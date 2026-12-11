import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/order.dart';
import '../../../providers/trading_provider.dart';
import '../../../shared/widgets/content_width.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/labeled_value.dart';
import '../../../shared/widgets/page_scaffold.dart';
import '../../../shared/widgets/panel.dart';
import '../widgets/order_table.dart';
import '../widgets/order_tile.dart';

/// Content at least this wide shows orders as a table.
const double _tableFrom = 760;

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  /// Null shows both sides.
  OrderSide? _filter;

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(accountProvider.select((a) => a.orders));
    final wide = Breakpoints.isWideNav(context);
    final shown = _filter == null
        ? orders
        : orders.where((o) => o.side == _filter).toList();

    final Widget body;
    if (orders.isEmpty) {
      body = const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No orders yet',
        message: 'Completed buy and sell orders will be listed here.',
      );
    } else {
      final content = _content(orders, shown);
      body = wide ? content : ContentWidth(child: content);
    }

    return PageScaffold(
      title: 'Order history',
      subtitle: 'Every executed order, newest first',
      body: body,
    );
  }

  Widget _content(List<Order> all, List<Order> shown) {
    final padding = Breakpoints.isWideNav(context) ? 24.0 : 16.0;
    var realised = Decimal.zero;
    for (final order in all) {
      realised += order.realisedPnl ?? Decimal.zero;
    }
    final buys = all.where((o) => o.side == OrderSide.buy).length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final table = constraints.maxWidth >= _tableFrom;
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(padding, 4, padding, 12),
              sliver: SliverList.list(
                children: [
                  Panel(
                    child: Row(
                      children: [
                        Expanded(
                          child: LabeledValue(
                            label: 'Orders',
                            value: '${all.length}',
                          ),
                        ),
                        Expanded(
                          child: LabeledValue(
                            label: 'Buys · Sells',
                            value: '$buys · ${all.length - buys}',
                          ),
                        ),
                        Expanded(
                          child: LabeledValue(
                            label: 'Realised P&L',
                            value: Formatters.inr(realised, signed: true),
                            color: AppColors.movement(realised),
                            alignEnd: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final option in <OrderSide?>[
                        null,
                        OrderSide.buy,
                        OrderSide.sell,
                      ])
                        ChoiceChip(
                          label: Text(option?.label ?? 'All'),
                          showCheckmark: false,
                          selected: option == _filter,
                          selectedColor:
                              AppColors.accent.withValues(alpha: 0.2),
                          onSelected: (_) => setState(() => _filter = option),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (shown.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.filter_list_off,
                  title: 'No matching orders',
                  message: 'Try a different filter.',
                ),
              )
            else if (table)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(padding, 0, padding, 24),
                sliver: SliverToBoxAdapter(
                  child: Panel(
                    padding: EdgeInsets.zero,
                    child: OrderTable(orders: shown),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(bottom: 24),
                sliver: SliverList.separated(
                  itemCount: shown.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) => OrderTile(order: shown[i]),
                ),
              ),
          ],
        );
      },
    );
  }
}
