import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/navigation.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/app_settings.dart';
import '../../../models/order.dart';
import '../../../providers/holdings_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/trading_provider.dart';
import '../../../shared/widgets/content_width.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/feed_status_chip.dart';
import '../../../shared/widgets/page_scaffold.dart';
import '../../../shared/widgets/panel.dart';
import '../widgets/allocation_panel.dart';
import '../widgets/holding_table.dart';
import '../widgets/holding_tile.dart';
import '../widgets/portfolio_summary_card.dart';

/// Content at least this wide shows holdings as a table.
const double _tableFrom = 900;

class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasHoldings = ref.watch(
      accountProvider.select((a) => a.holdings.isNotEmpty),
    );
    final wide = Breakpoints.isWideNav(context);
    return PageScaffold(
      title: 'Holdings',
      subtitle: 'Live valuation from the simulated market feed',
      appBarOnlyActions: [
        const FeedStatusChip(),
        IconButton(
          tooltip: 'Order history',
          icon: const Icon(Icons.receipt_long_outlined),
          onPressed: () => openOrders(context),
        ),
      ],
      body: hasHoldings
          ? (wide
              ? const _HoldingsList(padding: 24)
              : const ContentWidth(child: _HoldingsList(padding: 16)))
          : EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No holdings yet',
              message: 'Stocks you buy will appear here with live profit and '
                  'loss.',
              actionLabel: 'Explore market',
              onAction: () => context.go(Routes.market),
            ),
    );
  }
}

class _HoldingsList extends ConsumerWidget {
  const _HoldingsList({required this.padding});

  final double padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbols = ref.watch(sortedHoldingSymbolsProvider).split(',');
    final sort = ref.watch(settingsProvider.select((s) => s.holdingSort));
    final ascending =
        ref.watch(settingsProvider.select((s) => s.sortAscending));

    return LayoutBuilder(
      builder: (context, constraints) {
        final table = constraints.maxWidth >= _tableFrom;
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(padding, 4, padding, 12),
              sliver: SliverList.list(
                children: [
                  PortfolioSummaryCard(wide: table),
                  const SizedBox(height: 12),
                  const AllocationPanel(),
                ],
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Text('SORT BY', style: AppTextStyles.label),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final option in HoldingSort.values)
                            ChoiceChip(
                              label: Text(option.label),
                              showCheckmark: false,
                              selected: option == sort,
                              selectedColor:
                                  AppColors.accent.withValues(alpha: 0.2),
                              avatar: option == sort
                                  ? Icon(
                                      ascending
                                          ? Icons.arrow_upward
                                          : Icons.arrow_downward,
                                      size: 14,
                                    )
                                  : null,
                              onSelected: (_) => ref
                                  .read(settingsProvider.notifier)
                                  .sortHoldings(option),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (table)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(padding, 12, padding, 24),
                sliver: SliverToBoxAdapter(
                  child: Panel(
                    padding: EdgeInsets.zero,
                    child: HoldingTable(
                      symbols: symbols,
                      onTap: (symbol) =>
                          openStock(context, symbol, side: OrderSide.sell),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.only(top: 12, bottom: 24),
                sliver: SliverList.separated(
                  itemCount: symbols.length,
                  separatorBuilder: (_, _) => const Divider(),
                  itemBuilder: (context, i) => HoldingTile(
                    key: ValueKey(symbols[i]),
                    symbol: symbols[i],
                    onTap: () => openStock(
                      context,
                      symbols[i],
                      side: OrderSide.sell,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
