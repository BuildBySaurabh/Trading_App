import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/money.dart';
import '../../../models/order.dart';
import '../../../providers/market_provider.dart';
import '../../../providers/trading_provider.dart';
import '../../../services/trading_service.dart';
import '../../../shared/widgets/panel.dart';

/// Live estimate, balance, position and any reason the order would fail.
class OrderSummary extends ConsumerWidget {
  const OrderSummary({
    super.key,
    required this.symbol,
    required this.side,
    required this.quantityText,
  });

  final String symbol;
  final OrderSide side;
  final String quantityText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ltp = ref.watch(quoteProvider(symbol).select((q) => q.ltp));
    final account = ref.watch(accountProvider);
    final quantity = TradingService.parseQuantity(quantityText);
    final estimate =
        quantity == null ? Decimal.zero : Money.times(ltp, quantity);

    String? problem;
    if (quantityText.isNotEmpty && quantity == null) {
      problem = 'Quantity must be a whole number from 1 to 10,00,000.';
    } else if (quantity != null) {
      problem = ref
          .watch(tradingServiceProvider)
          .validate(
            account: account,
            symbol: symbol,
            side: side,
            quantity: quantity,
            price: ltp,
          )
          ?.message;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Panel(
          color: AppColors.surfaceAlt,
          child: Column(
            children: [
              _line(
                side == OrderSide.buy ? 'Estimated cost' : 'Estimated proceeds',
                Formatters.inr(estimate),
                valueKey: const Key('estimated-value'),
              ),
              const SizedBox(height: 10),
              _line(
                'Available balance',
                Formatters.inr(account.cash),
                valueKey: const Key('available-balance'),
              ),
              const SizedBox(height: 10),
              _line('Shares owned', '${account.quantityOf(symbol)}'),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 160),
          alignment: Alignment.topLeft,
          child: problem == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.negative,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          problem,
                          key: const Key('order-problem'),
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.negative,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _line(String label, String value, {Key? valueKey}) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTextStyles.caption)),
        Flexible(
          child: Text(
            value,
            key: valueKey,
            style: AppTextStyles.number,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
