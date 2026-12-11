import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/stock_catalog.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/order.dart';
import '../../../providers/selected_stock_provider.dart';
import '../../../shared/widgets/content_width.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/feed_status_chip.dart';
import '../../../shared/widgets/page_scaffold.dart';
import '../../../shared/widgets/panel.dart';
import '../../../shared/widgets/stock_row.dart';
import '../widgets/index_card.dart';
import '../widgets/market_breadth.dart';
import '../widgets/market_table.dart';
import '../widgets/stock_detail_panel.dart';

/// Below this much body height the whole page scrolls, so that every row of the
/// table is shown in full. Above it the table scrolls on its own beneath the
/// overview cards.
const double _pageScrollBelow = 700;

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  final TextEditingController _filter = TextEditingController();

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = Breakpoints.isWideNav(context);
    return PageScaffold(
      title: 'Market',
      subtitle: 'Simulated NSE stocks with a live feed. Not real market data.',
      appBarOnlyActions: const [FeedStatusChip()],
      body: wide ? _wide() : ContentWidth(child: _narrow()),
    );
  }

  // ---- narrow: one scroll view, so every stock can be reached ----
  Widget _narrow() {
    final stocks = StockCatalog.search(_filter.text);
    return CustomScrollView(
      slivers: [
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                Expanded(child: IndexCard(indexPosition: 0)),
                SizedBox(width: 8),
                Expanded(child: IndexCard(indexPosition: 1)),
              ],
            ),
          ),
        ),
        const SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
          sliver: SliverToBoxAdapter(child: MarketBreadth()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          sliver: SliverToBoxAdapter(
            child: TextField(
              controller: _filter,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Filter by symbol or company',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _filter.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear filter',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => setState(_filter.clear),
                      ),
              ),
            ),
          ),
        ),
        if (stocks.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.search_off,
              title: 'No matches',
              message: 'Try a different symbol or company name.',
            ),
          )
        else
          SliverList.separated(
            itemCount: stocks.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, i) => StockRow(
              key: ValueKey(stocks[i].symbol),
              stock: stocks[i],
              onTap: () => openStock(context, stocks[i].symbol),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
      ],
    );
  }

  // ---- wide: overview cards, table and detail panel ----
  Widget _wide() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoPane = constraints.maxWidth >= Breakpoints.marketTwoPane;
        final pageScroll = constraints.maxHeight < _pageScrollBelow;
        final selected = ref.watch(selectedStockProvider);

        final table = Panel(
          padding: EdgeInsets.zero,
          child: Column(
            mainAxisSize: pageScroll ? MainAxisSize.min : MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('Stocks', style: AppTextStyles.title),
                        const SizedBox(width: 8),
                        Text(
                          '${StockCatalog.all.length} listed',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Day change is measured against the previous close. The '
                      'arrow beside a price is its last tick.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              if (pageScroll)
                MarketTable(
                  stocks: StockCatalog.all,
                  selected: twoPane ? selected : null,
                  scrollable: false,
                  onSelect: (symbol) => _onSelect(symbol, twoPane),
                )
              else
                Expanded(
                  child: MarketTable(
                    stocks: StockCatalog.all,
                    selected: twoPane ? selected : null,
                    onSelect: (symbol) => _onSelect(symbol, twoPane),
                  ),
                ),
            ],
          ),
        );

        StockDetailPanel detail() => StockDetailPanel(
              symbol: selected,
              scrollable: !pageScroll,
              onTrade: (OrderSide side) =>
                  openStock(context, selected, side: side),
            );

        const overview = SizedBox(
          height: 112,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: IndexCard(indexPosition: 0)),
              SizedBox(width: 16),
              Expanded(child: IndexCard(indexPosition: 1)),
              SizedBox(width: 16),
              Expanded(child: MarketBreadth()),
            ],
          ),
        );

        if (pageScroll) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: [
                overview,
                const SizedBox(height: 16),
                if (twoPane)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: table),
                      const SizedBox(width: 16),
                      SizedBox(width: 380, child: detail()),
                    ],
                  )
                else
                  table,
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            children: [
              overview,
              const SizedBox(height: 16),
              Expanded(
                child: twoPane
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: table),
                          const SizedBox(width: 16),
                          SizedBox(width: 380, child: detail()),
                        ],
                      )
                    : table,
              ),
            ],
          ),
        );
      },
    );
  }

  /// With a detail panel a click selects the stock. Without one there is
  /// nowhere to show details, so it opens the trading ticket.
  void _onSelect(String symbol, bool twoPane) {
    if (twoPane) {
      ref.read(selectedStockProvider.notifier).select(symbol);
    } else {
      openStock(context, symbol);
    }
  }
}
