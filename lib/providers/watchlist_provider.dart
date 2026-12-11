import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exceptions.dart';
import '../core/utils/id_generator.dart';
import '../models/watchlist.dart';
import '../services/watchlist_service.dart';
import 'settings_provider.dart';
import 'storage_provider.dart';

class WatchlistNotifier extends Notifier<List<Watchlist>> {
  static const WatchlistService _service = WatchlistService();

  @override
  List<Watchlist> build() =>
      ref.read(storageProvider).loadWatchlists() ??
      const [
        Watchlist(
          id: 'default',
          name: 'My Watchlist',
          symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'SBIN'],
        ),
      ];

  /// Returns an error message, or null on success. A new list is selected.
  String? create(String name) {
    final id = IdGenerator.next('wl');
    final error = _apply(() => _service.create(state, id, name));
    if (error == null) {
      ref.read(settingsProvider.notifier).selectWatchlist(id);
    }
    return error;
  }

  String? rename(String id, String name) =>
      _apply(() => _service.rename(state, id, name));

  void delete(String id) => _apply(() => _service.delete(state, id));

  void addSymbol(String id, String symbol) =>
      _apply(() => _service.addSymbol(state, id, symbol));

  void removeSymbol(String id, String symbol) =>
      _apply(() => _service.removeSymbol(state, id, symbol));

  void reorder(String id, int oldIndex, int newIndex) =>
      _apply(() => _service.reorder(state, id, oldIndex, newIndex));

  String? _apply(List<Watchlist> Function() change) {
    try {
      state = change();
      ref.read(storageProvider).saveWatchlists(state).catchError((Object _) {});
      return null;
    } on WatchlistException catch (e) {
      return e.message;
    }
  }
}

final watchlistsProvider =
    NotifierProvider<WatchlistNotifier, List<Watchlist>>(
  WatchlistNotifier.new,
);

/// The list on screen: the saved selection, else the first, else null.
final selectedWatchlistProvider = Provider<Watchlist?>((ref) {
  final lists = ref.watch(watchlistsProvider);
  final id = ref.watch(settingsProvider.select((s) => s.selectedWatchlistId));
  if (lists.isEmpty) return null;
  return lists.firstWhere((w) => w.id == id, orElse: () => lists.first);
});
