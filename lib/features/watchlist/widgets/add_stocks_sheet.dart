import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_text_styles.dart';
import '../../../providers/watchlist_provider.dart';
import '../../../shared/widgets/stock_picker_sheet.dart';

/// Tick stocks to add them to a watchlist, untick to remove.
class AddStocksSheet extends ConsumerWidget {
  const AddStocksSheet({super.key, required this.watchlistId});

  final String watchlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbols = ref.watch(
          watchlistsProvider.select(
            (lists) => lists
                .where((w) => w.id == watchlistId)
                .map((w) => w.symbols)
                .firstOrNull,
          ),
        ) ??
        const <String>[];
    final notifier = ref.read(watchlistsProvider.notifier);

    return StockSearchList(
      title: 'Add or remove stocks',
      itemBuilder: (context, stock) => CheckboxListTile(
        value: symbols.contains(stock.symbol),
        title: Text(stock.symbol, style: AppTextStyles.symbol),
        subtitle: Text(stock.name, style: AppTextStyles.caption),
        onChanged: (selected) => selected == true
            ? notifier.addSymbol(watchlistId, stock.symbol)
            : notifier.removeSymbol(watchlistId, stock.symbol),
      ),
    );
  }
}
