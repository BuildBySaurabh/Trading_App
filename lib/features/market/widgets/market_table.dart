import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/stock.dart';
import '../../../providers/market_provider.dart';
import '../../../shared/widgets/change_badge.dart';
import '../../../shared/widgets/price_chart.dart';
import '../../../shared/widgets/tick_arrow.dart';

const double _trendWidth = 120;
const double _hideTrendBelow = 560;

/// Stock table with column headings, live prices and sparklines.
///
/// With [scrollable] the rows scroll inside the space they are given and the
/// header stays put. Without it the table takes its full height, for use inside
/// a page that scrolls.
class MarketTable extends StatefulWidget {
  const MarketTable({
    super.key,
    required this.stocks,
    required this.onSelect,
    this.selected,
    this.scrollable = true,
  });

  final List<Stock> stocks;
  final String? selected;
  final ValueChanged<String> onSelect;
  final bool scrollable;

  @override
  State<MarketTable> createState() => _MarketTableState();
}

class _MarketTableState extends State<MarketTable> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showTrend = constraints.maxWidth >= _hideTrendBelow;
        final scrollable = widget.scrollable;
        final rows = ListView.separated(
          controller: scrollable ? _controller : null,
          shrinkWrap: !scrollable,
          physics: scrollable ? null : const NeverScrollableScrollPhysics(),
          itemCount: widget.stocks.length,
          separatorBuilder: (_, _) => const Divider(),
          itemBuilder: (context, i) => _MarketRow(
            key: ValueKey(widget.stocks[i].symbol),
            stock: widget.stocks[i],
            selected: widget.stocks[i].symbol == widget.selected,
            showTrend: showTrend,
            onTap: () => widget.onSelect(widget.stocks[i].symbol),
          ),
        );
        return Column(
          mainAxisSize: scrollable ? MainAxisSize.max : MainAxisSize.min,
          children: [
            _HeaderRow(showTrend: showTrend),
            const Divider(),
            if (scrollable)
              Expanded(
                child: Scrollbar(
                  controller: _controller,
                  thumbVisibility: true,
                  child: rows,
                ),
              )
            else
              rows,
          ],
        );
      },
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.showTrend});

  final bool showTrend;

  @override
  Widget build(BuildContext context) {
    Widget cell(String text, int flex, {bool end = true}) => Expanded(
          flex: flex,
          child: Text(
            text,
            textAlign: end ? TextAlign.end : TextAlign.start,
            style: AppTextStyles.label,
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          cell('STOCK', 4, end: false),
          if (showTrend) const SizedBox(width: _trendWidth),
          cell('LTP', 2),
          cell('DAY CHANGE', 2),
          cell('DAY %', 2),
        ],
      ),
    );
  }
}

class _MarketRow extends ConsumerWidget {
  const _MarketRow({
    super.key,
    required this.stock,
    required this.selected,
    required this.showTrend,
    required this.onTap,
  });

  final Stock stock;
  final bool selected;
  final bool showTrend;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(stock.symbol));
    final changeColor = AppColors.movement(quote.change);

    return Material(
      color: selected
          ? AppColors.accent.withValues(alpha: 0.09)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: AppColors.hover,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(stock.symbol, style: AppTextStyles.symbol),
                    const SizedBox(height: 3),
                    Text(
                      stock.name,
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (showTrend)
                SizedBox(
                  width: _trendWidth,
                  child: Center(
                    child: PriceChart(
                      symbol: stock.symbol,
                      width: 96,
                      height: 32,
                    ),
                  ),
                ),
              // Price is neutral; the arrow is the last tick.
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TickArrow(
                        current: quote.ltp,
                        previous: quote.previousPrice,
                        size: 16,
                      ),
                      Flexible(
                        child: Text(
                          Formatters.number(quote.ltp),
                          style: AppTextStyles.number,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  Formatters.signedNumber(quote.change),
                  textAlign: TextAlign.end,
                  style: AppTextStyles.number.copyWith(color: changeColor),
                ),
              ),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ChangeBadge(
                      change: quote.change,
                      percent: quote.changePercent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
