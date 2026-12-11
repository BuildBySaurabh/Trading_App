import '../core/constants/app_constants.dart';

enum HoldingSort {
  name('Name'),
  currentValue('Current value'),
  pnl('P&L');

  const HoldingSort(this.label);

  final String label;
}

/// User preferences.
class AppSettings {
  const AppSettings({
    this.updatesPerSecond = AppConstants.normalUpdatesPerSecond,
    this.selectedWatchlistId,
    this.holdingSort = HoldingSort.currentValue,
    this.sortAscending = false,
    this.tradeSymbol = 'RELIANCE',
  });

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        updatesPerSecond: ((json['updatesPerSecond'] as int?) ??
                AppConstants.normalUpdatesPerSecond)
            .clamp(
          AppConstants.minUpdatesPerSecond,
          AppConstants.maxUpdatesPerSecond,
        ),
        selectedWatchlistId: json['selectedWatchlistId'] as String?,
        holdingSort: HoldingSort.values.byName(
          (json['holdingSort'] as String?) ?? HoldingSort.currentValue.name,
        ),
        sortAscending: (json['sortAscending'] as bool?) ?? false,
        tradeSymbol: (json['tradeSymbol'] as String?) ?? 'RELIANCE',
      );

  final int updatesPerSecond;
  final String? selectedWatchlistId;
  final HoldingSort holdingSort;
  final bool sortAscending;

  /// Stock last opened on the Trade tab.
  final String tradeSymbol;

  AppSettings copyWith({
    int? updatesPerSecond,
    String? selectedWatchlistId,
    HoldingSort? holdingSort,
    bool? sortAscending,
    String? tradeSymbol,
  }) =>
      AppSettings(
        updatesPerSecond: updatesPerSecond ?? this.updatesPerSecond,
        selectedWatchlistId: selectedWatchlistId ?? this.selectedWatchlistId,
        holdingSort: holdingSort ?? this.holdingSort,
        sortAscending: sortAscending ?? this.sortAscending,
        tradeSymbol: tradeSymbol ?? this.tradeSymbol,
      );

  Map<String, dynamic> toJson() => {
        'updatesPerSecond': updatesPerSecond,
        'selectedWatchlistId': selectedWatchlistId,
        'holdingSort': holdingSort.name,
        'sortAscending': sortAscending,
        'tradeSymbol': tradeSymbol,
      };
}
