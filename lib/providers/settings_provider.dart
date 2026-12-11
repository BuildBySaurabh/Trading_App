import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import 'market_provider.dart';
import 'storage_provider.dart';

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.read(storageProvider).loadSettings();

  void setUpdatesPerSecond(int value) {
    ref.read(marketServiceProvider).setUpdatesPerSecond(value);
    _save(state.copyWith(updatesPerSecond: value));
  }

  void selectWatchlist(String id) =>
      _save(state.copyWith(selectedWatchlistId: id));

  /// Choosing the active sort again flips its direction.
  void sortHoldings(HoldingSort sort) {
    final ascending = sort == state.holdingSort
        ? !state.sortAscending
        : sort == HoldingSort.name;
    _save(state.copyWith(holdingSort: sort, sortAscending: ascending));
  }

  void setTradeSymbol(String symbol) =>
      _save(state.copyWith(tradeSymbol: symbol));

  void _save(AppSettings next) {
    state = next;
    ref.read(storageProvider).saveSettings(next).catchError((Object _) {});
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
