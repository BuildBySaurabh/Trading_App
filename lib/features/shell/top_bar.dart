import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/navigation.dart';
import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../providers/selected_stock_provider.dart';
import '../../providers/trading_provider.dart';
import '../../shared/widgets/feed_status_chip.dart';
import '../../shared/widgets/stock_picker_sheet.dart';

/// Header of the wide layout: stock search, wallet balance and feed status.
class TopBar extends ConsumerWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 64,
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: const _SearchLauncher(),
              ),
            ),
          ),
          const SizedBox(width: 16),
          const _WalletChip(),
          const SizedBox(width: 12),
          const FeedStatusChip(),
        ],
      ),
    );
  }
}

/// Global search: finds any stock and opens its details. The Market table has
/// no search of its own on wide layouts because it lists every stock.
class _SearchLauncher extends ConsumerWidget {
  const _SearchLauncher();

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final symbol = await pickStock(context, title: 'Search stocks');
    if (symbol == null || !context.mounted) return;
    // From the Trade tab, switch the ticket instead of leaving it.
    final onTradeTab = GoRouterState.of(context).uri.path == Routes.trade;
    if (Breakpoints.marketHasDetailPanel(context) && !onTradeTab) {
      // Show the stock in the Market detail panel.
      ref.read(selectedStockProvider.notifier).select(symbol);
      context.go(Routes.market);
    } else {
      openStock(context, symbol);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('global-search'),
        onTap: () => _open(context, ref),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Icon(Icons.search, size: 18, color: AppColors.textSecondary),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search stocks and open details',
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletChip extends ConsumerWidget {
  const _WalletChip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cash = ref.watch(accountProvider.select((a) => a.cash));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.account_balance_wallet_outlined,
            size: 16,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          const Text('Wallet', style: AppTextStyles.caption),
          const SizedBox(width: 8),
          Text(
            Formatters.inr(cash),
            key: const Key('wallet-balance'),
            style: AppTextStyles.number,
          ),
        ],
      ),
    );
  }
}
