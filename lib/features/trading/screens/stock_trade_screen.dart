import 'package:flutter/material.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/stock_catalog.dart';
import '../../../models/order.dart';
import '../../../shared/widgets/content_width.dart';
import '../../../shared/widgets/feed_status_chip.dart';
import '../widgets/trade_ticket.dart';

/// Ticket opened as its own page by tapping a stock on narrow layouts.
class StockTradeScreen extends StatelessWidget {
  const StockTradeScreen({super.key, required this.symbol, required this.side});

  final String symbol;
  final OrderSide side;

  @override
  Widget build(BuildContext context) {
    final stock = StockCatalog.find(symbol)!;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(stock.symbol, style: AppTextStyles.title),
            Text(stock.name, style: AppTextStyles.caption),
          ],
        ),
        actions: const [FeedStatusChip()],
      ),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: TradeTicket(symbol: symbol, initialSide: side),
        ),
      ),
    );
  }
}
