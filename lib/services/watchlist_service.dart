import '../core/constants/app_constants.dart';
import '../core/constants/stock_catalog.dart';
import '../core/errors/app_exceptions.dart';
import '../models/watchlist.dart';

/// Pure rules for managing watchlists. Every method returns a new list.
class WatchlistService {
  const WatchlistService();

  List<Watchlist> create(List<Watchlist> lists, String id, String name) => [
        ...lists,
        Watchlist(id: id, name: _validName(lists, name)),
      ];

  List<Watchlist> rename(List<Watchlist> lists, String id, String name) {
    final valid = _validName(lists, name, excludingId: id);
    return _update(lists, id, (w) => w.copyWith(name: valid));
  }

  List<Watchlist> delete(List<Watchlist> lists, String id) =>
      lists.where((w) => w.id != id).toList();

  List<Watchlist> addSymbol(List<Watchlist> lists, String id, String symbol) {
    if (!StockCatalog.contains(symbol)) {
      throw WatchlistException('Unknown stock $symbol.');
    }
    return _update(
      lists,
      id,
      (w) => w.symbols.contains(symbol)
          ? w
          : w.copyWith(symbols: [...w.symbols, symbol]),
    );
  }

  List<Watchlist> removeSymbol(
    List<Watchlist> lists,
    String id,
    String symbol,
  ) =>
      _update(
        lists,
        id,
        (w) => w.copyWith(
          symbols: w.symbols.where((s) => s != symbol).toList(),
        ),
      );

  /// Indices follow the ReorderableListView.onReorder convention, where
  /// [newIndex] is counted before the dragged item is removed.
  List<Watchlist> reorder(
    List<Watchlist> lists,
    String id,
    int oldIndex,
    int newIndex,
  ) =>
      _update(lists, id, (w) {
        final symbols = List<String>.of(w.symbols);
        final target = newIndex > oldIndex ? newIndex - 1 : newIndex;
        final moved = symbols.removeAt(oldIndex);
        symbols.insert(target, moved);
        return w.copyWith(symbols: symbols);
      });

  List<Watchlist> _update(
    List<Watchlist> lists,
    String id,
    Watchlist Function(Watchlist) change,
  ) =>
      [for (final w in lists) w.id == id ? change(w) : w];

  String _validName(
    List<Watchlist> lists,
    String name, {
    String? excludingId,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const WatchlistException('Enter a name for the watchlist.');
    }
    if (trimmed.length > AppConstants.maxWatchlistNameLength) {
      throw const WatchlistException(
        'Names can be at most '
        '${AppConstants.maxWatchlistNameLength} characters.',
      );
    }
    final taken = lists.any(
      (w) =>
          w.id != excludingId &&
          w.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (taken) {
      throw const WatchlistException('A watchlist with this name exists.');
    }
    return trimmed;
  }
}
