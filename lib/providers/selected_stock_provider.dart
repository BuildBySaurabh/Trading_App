import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/stock_catalog.dart';

/// The stock shown in the Market detail panel. Set by clicking a table row or
/// by the global search. Not saved between launches.
class SelectedStockNotifier extends Notifier<String> {
  @override
  String build() => StockCatalog.all.first.symbol;

  void select(String symbol) {
    if (StockCatalog.contains(symbol)) state = symbol;
  }
}

final selectedStockProvider =
    NotifierProvider<SelectedStockNotifier, String>(SelectedStockNotifier.new);
