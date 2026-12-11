import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/id_generator.dart';
import '../../../models/order.dart';
import '../../../providers/trading_provider.dart';
import '../../../shared/widgets/stock_chart_card.dart';
import '../../../shared/widgets/stock_stats.dart';
import '../../../services/trading_service.dart';
import '../../../shared/widgets/panel.dart';
import '../../../shared/widgets/price_chart.dart';
import 'order_confirmation_sheet.dart';
import 'order_summary.dart';
import 'quote_header.dart';
import 'side_selector.dart';

/// Window width from which the ticket uses two columns.
const double _twoColumnFrom = 860;

/// The Buy/Sell form. It only collects input; execution and validation live in
/// the account provider and trading service.
class TradeTicket extends ConsumerStatefulWidget {
  const TradeTicket({
    super.key,
    required this.symbol,
    this.initialSide = OrderSide.buy,
    this.header,
  });

  final String symbol;
  final OrderSide initialSide;

  /// Optional widget above the price, e.g. the stock selector.
  final Widget? header;

  @override
  ConsumerState<TradeTicket> createState() => _TradeTicketState();
}

class _TradeTicketState extends ConsumerState<TradeTicket> {
  final TextEditingController _quantity = TextEditingController();
  late OrderSide _side = widget.initialSide;

  /// One id per order intent; the trading service refuses to reuse it.
  String _orderId = IdGenerator.next('ord');
  bool _submitting = false;

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  void _setQuantity(int value) {
    final text = value <= 0 ? '' : '$value';
    setState(() {
      _quantity.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    });
  }

  void _step(int delta) {
    final current = TradingService.parseQuantity(_quantity.text) ?? 0;
    _setQuantity(current + delta);
  }

  Future<void> _submit() async {
    // Set synchronously so a double tap cannot get past this line twice.
    if (_submitting) return;
    final quantity = TradingService.parseQuantity(_quantity.text);
    if (quantity == null) {
      context.showMessage('Enter a whole number of shares greater than zero.');
      return;
    }
    _submitting = true;
    setState(() {});
    FocusScope.of(context).unfocus();

    var viewOrders = false;
    try {
      final order = await ref.read(accountProvider.notifier).placeOrder(
            orderId: _orderId,
            symbol: widget.symbol,
            side: _side,
            quantity: quantity,
          );
      if (!mounted) return;
      _orderId = IdGenerator.next('ord');
      setState(_quantity.clear);
      viewOrders = await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            useRootNavigator: true,
            constraints: const BoxConstraints(maxWidth: 480),
            builder: (_) => OrderConfirmationSheet(order: order),
          ) ??
          false;
    } on TradeException catch (e) {
      if (mounted) context.showMessage(e.message);
    } catch (_) {
      if (mounted) {
        context.showMessage('The order could not be saved. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
    if (viewOrders && mounted) openOrders(context);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= _twoColumnFrom ? _twoColumns() : _singleColumn(),
    );
  }

  Widget _quoteCard({required double chartHeight, required bool axis}) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QuoteHeader(symbol: widget.symbol),
          const SizedBox(height: 16),
          if (axis)
            StockChartCard(symbol: widget.symbol, height: chartHeight)
          else
            PriceChart(symbol: widget.symbol, height: chartHeight, fill: true),
        ],
      ),
    );
  }

  /// Side, quantity, summary and the submit button.
  List<Widget> _form() {
    return [
      SideSelector(
        value: _side,
        onChanged: (side) => setState(() => _side = side),
      ),
      const SizedBox(height: 16),
      const Text('Quantity', style: AppTextStyles.caption),
      const SizedBox(height: 6),
      Row(
        children: [
          IconButton.outlined(
            tooltip: 'Decrease quantity',
            onPressed: () => _step(-1),
            icon: const Icon(Icons.remove),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const Key('quantity-field'),
              controller: _quantity,
              textAlign: TextAlign.center,
              style: AppTextStyles.number.copyWith(fontSize: 18),
              keyboardType: TextInputType.number,
              // Deliberately permissive: invalid text is shown with an
              // explanation rather than silently dropped.
              inputFormatters: [LengthLimitingTextInputFormatter(9)],
              decoration: const InputDecoration(hintText: '0'),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            tooltip: 'Increase quantity',
            onPressed: () => _step(1),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final preset in const [1, 5, 10, 25])
            ActionChip(
              label: Text('$preset'),
              onPressed: () => _setQuantity(preset),
            ),
          if (_side == OrderSide.sell)
            ActionChip(
              label: const Text('All'),
              onPressed: () => _setQuantity(
                ref.read(accountProvider).quantityOf(widget.symbol),
              ),
            ),
        ],
      ),
      const SizedBox(height: 16),
      OrderSummary(
        symbol: widget.symbol,
        side: _side,
        quantityText: _quantity.text,
      ),
      const SizedBox(height: 16),
      FilledButton(
        key: const Key('place-order'),
        style: FilledButton.styleFrom(
          backgroundColor: sideColor(_side),
          minimumSize: const Size(64, 52),
        ),
        onPressed: _submitting ? null : _submit,
        child: Text(
          _submitting ? 'Placing order…' : '${_side.label} ${widget.symbol}',
        ),
      ),
      const SizedBox(height: 10),
      const Text(
        'Market order. Executes at the latest price when you submit, which '
        'may differ slightly from the estimate. Simulated, not real money.',
        textAlign: TextAlign.center,
        style: AppTextStyles.caption,
      ),
    ];
  }

  Widget _singleColumn() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        if (widget.header != null) ...[
          widget.header!,
          const SizedBox(height: 12),
        ],
        _quoteCard(chartHeight: 90, axis: false),
        const SizedBox(height: 16),
        ..._form(),
      ],
    );
  }

  /// Wide layout: market information on the left, the order form on the right.
  Widget _twoColumns() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              children: [
                if (widget.header != null) ...[
                  widget.header!,
                  const SizedBox(height: 16),
                ],
                _quoteCard(chartHeight: 240, axis: true),
                const SizedBox(height: 16),
                Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('KEY FIGURES', style: AppTextStyles.label),
                      const SizedBox(height: 14),
                      StockStats(symbol: widget.symbol),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          SizedBox(
            width: 400,
            child: ListView(
              children: [
                Panel(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: _form(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
