import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/navigation.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/stock_catalog.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/utils/responsive.dart';
import '../../../models/watchlist.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/watchlist_provider.dart';
import '../../../shared/widgets/content_width.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/feed_status_chip.dart';
import '../../../shared/widgets/page_scaffold.dart';
import '../../../shared/widgets/panel.dart';
import '../../../shared/widgets/stock_row.dart';
import '../widgets/add_stocks_sheet.dart';
import '../widgets/watchlist_name_dialog.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen> {
  bool _editing = false;

  void _create() {
    showDialog<void>(
      context: context,
      builder: (_) => WatchlistNameDialog(
        title: 'New watchlist',
        onSubmit: ref.read(watchlistsProvider.notifier).create,
      ),
    );
  }

  void _rename(Watchlist list) {
    showDialog<void>(
      context: context,
      builder: (_) => WatchlistNameDialog(
        title: 'Rename watchlist',
        initialName: list.name,
        onSubmit: (name) =>
            ref.read(watchlistsProvider.notifier).rename(list.id, name),
      ),
    );
  }

  Future<void> _delete(Watchlist list) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete watchlist?'),
        content: Text('"${list.name}" will be removed. Holdings are not '
            'affected.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.negative),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    ref.read(watchlistsProvider.notifier).delete(list.id);
    setState(() => _editing = false);
    context.showMessage('Watchlist deleted');
  }

  void _addStocks(Watchlist list) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => AddStocksSheet(watchlistId: list.id),
    );
  }

  void _select(Watchlist list) {
    setState(() => _editing = false);
    ref.read(settingsProvider.notifier).selectWatchlist(list.id);
  }

  @override
  Widget build(BuildContext context) {
    final lists = ref.watch(watchlistsProvider);
    final selected = ref.watch(selectedWatchlistProvider);
    final wide = Breakpoints.isWideNav(context);

    return PageScaffold(
      title: 'Watchlists',
      subtitle: 'Follow the stocks you care about',
      appBarOnlyActions: const [FeedStatusChip()],
      actions: [
        IconButton(
          tooltip: 'New watchlist',
          icon: const Icon(Icons.add),
          onPressed: _create,
        ),
      ],
      body: selected == null
          ? EmptyState(
              icon: Icons.bookmark_add_outlined,
              title: 'No watchlists',
              message: 'Create a watchlist to follow the stocks you care about.',
              actionLabel: 'Create watchlist',
              onAction: _create,
            )
          : wide
              ? _wide(lists, selected)
              : ContentWidth(
                  child: Column(
                    children: [
                      _tabs(lists, selected),
                      _toolbar(selected),
                      const Divider(),
                      Expanded(child: _stocks(selected)),
                    ],
                  ),
                ),
    );
  }

  // ---- wide: watchlist selector on the left, stocks on the right ----
  Widget _wide(List<Watchlist> lists, Watchlist selected) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 272, child: _listPanel(lists, selected)),
          const SizedBox(width: 16),
          Expanded(
            child: Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _toolbar(selected, title: selected.name),
                  const Divider(),
                  Expanded(child: _stocks(selected)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _listPanel(List<Watchlist> lists, Watchlist selected) {
    return Panel(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: Row(
              children: [
                const Text('YOUR WATCHLISTS', style: AppTextStyles.label),
                const Spacer(),
                Text('${lists.length}', style: AppTextStyles.caption),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final list in lists)
                  ListTile(
                    key: ValueKey(list.id),
                    selected: list.id == selected.id,
                    selectedTileColor: AppColors.accent.withValues(alpha: 0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    title: Text(
                      list.name,
                      style: AppTextStyles.symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${list.symbols.length} '
                      '${list.symbols.length == 1 ? 'stock' : 'stocks'}',
                      style: AppTextStyles.caption,
                    ),
                    onTap: () => _select(list),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: _create,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New watchlist'),
            ),
          ),
        ],
      ),
    );
  }

  // ---- narrow: horizontal chips ----
  Widget _tabs(List<Watchlist> lists, Watchlist selected) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: lists.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final list = lists[i];
          return Center(
            child: ChoiceChip(
              label: Text(list.name),
              selected: list.id == selected.id,
              showCheckmark: false,
              selectedColor: AppColors.accent.withValues(alpha: 0.2),
              onSelected: (_) => _select(list),
            ),
          );
        },
      ),
    );
  }

  Widget _toolbar(Watchlist list, {String? title}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(title == null ? 8 : 16, 4, 8, 4),
      child: Row(
        children: [
          if (title != null) ...[
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          TextButton.icon(
            onPressed: () => _addStocks(list),
            icon: const Icon(Icons.add_circle_outline, size: 18),
            label: const Text('Add stocks'),
          ),
          if (title == null) const Spacer(),
          if (list.symbols.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _editing = !_editing),
              child: Text(_editing ? 'Done' : 'Edit'),
            ),
          PopupMenuButton<String>(
            tooltip: 'Watchlist options',
            onSelected: (value) =>
                value == 'rename' ? _rename(list) : _delete(list),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Rename')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stocks(Watchlist list) {
    if (list.symbols.isEmpty) {
      return EmptyState(
        icon: Icons.playlist_add,
        title: 'This watchlist is empty',
        message: 'Add stocks to track their prices here.',
        actionLabel: 'Browse stocks',
        onAction: () => _addStocks(list),
      );
    }
    final notifier = ref.read(watchlistsProvider.notifier);

    if (_editing) {
      return ReorderableListView.builder(
        buildDefaultDragHandles: false,
        itemCount: list.symbols.length,
        onReorder: (oldIndex, newIndex) =>
            notifier.reorder(list.id, oldIndex, newIndex),
        itemBuilder: (context, i) {
          final stock = StockCatalog.find(list.symbols[i])!;
          return Material(
            key: ValueKey(stock.symbol),
            color: AppColors.surface,
            child: StockRow(
              stock: stock,
              leading: ReorderableDragStartListener(
                index: i,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.drag_indicator,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              trailing: IconButton(
                tooltip: 'Remove ${stock.symbol}',
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: AppColors.negative,
                ),
                onPressed: () => notifier.removeSymbol(list.id, stock.symbol),
              ),
            ),
          );
        },
      );
    }

    return ListView.separated(
      itemCount: list.symbols.length,
      separatorBuilder: (_, _) => const Divider(),
      itemBuilder: (context, i) {
        final stock = StockCatalog.find(list.symbols[i])!;
        return StockRow(
          key: ValueKey(stock.symbol),
          stock: stock,
          onTap: () => openStock(context, stock.symbol),
        );
      },
    );
  }
}
