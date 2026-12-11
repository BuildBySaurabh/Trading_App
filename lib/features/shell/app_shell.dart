import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_colors.dart';
import '../../core/extensions/context_extensions.dart';
import '../../core/utils/responsive.dart';
import '../../providers/storage_provider.dart';
import '../../providers/trading_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../../shared/widgets/brand_mark.dart';
import 'top_bar.dart';

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<_Destination> _destinations = [
  _Destination('Market', Icons.show_chart, Icons.show_chart),
  _Destination('Watchlists', Icons.bookmark_border, Icons.bookmark),
  _Destination('Trade', Icons.swap_horiz, Icons.swap_horiz),
  _Destination('Holdings', Icons.pie_chart_outline, Icons.pie_chart),
  _Destination('Orders', Icons.receipt_long_outlined, Icons.receipt_long),
];

/// Number of tabs in the bottom bar. Orders is reached from an icon instead.
const int _bottomBarTabs = 4;

/// Navigation around the main tabs: a bottom bar on narrow windows, a rail
/// with a top bar on wide ones.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Load everything now so any recovery warning is reported at start-up.
      ref.read(accountProvider);
      ref.read(watchlistsProvider);
      final warnings = ref.read(storageProvider).warnings;
      if (warnings.isNotEmpty) context.showMessage(warnings.join(' '));
    });
  }

  void _select(int index) => widget.shell.goBranch(
        index,
        initialLocation: index == widget.shell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isWideNav(context)) return _narrow();
    return _wide(extended: Breakpoints.isSidebarExtended(context));
  }

  Widget _narrow() {
    return Scaffold(
      body: widget.shell,
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: widget.shell.currentIndex.clamp(0, _bottomBarTabs - 1),
          onDestinationSelected: _select,
          destinations: [
            for (final d in _destinations.take(_bottomBarTabs))
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
          ],
        ),
      ),
    );
  }

  Widget _wide({required bool extended}) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            labelType: extended ? null : NavigationRailLabelType.all,
            selectedIndex: widget.shell.currentIndex,
            onDestinationSelected: _select,
            leading: Padding(
              padding: EdgeInsets.fromLTRB(extended ? 4 : 0, 20, 0, 24),
              child: BrandMark(showName: extended),
            ),
            destinations: [
              for (final d in _destinations)
                NavigationRailDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: Text(d.label),
                  padding: const EdgeInsets.symmetric(vertical: 2),
                ),
            ],
          ),
          const VerticalDivider(),
          Expanded(
            child: Column(
              children: [
                const TopBar(),
                const Divider(),
                Expanded(child: widget.shell),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
