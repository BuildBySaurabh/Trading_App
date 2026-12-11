/// App-wide limits and defaults.
abstract final class AppConstants {
  static const String appName = 'TradeDesk';

  /// Starting wallet balance in rupees, kept as a string so it can be parsed
  /// into an exact Decimal.
  static const String initialCash = '100000';

  static const int normalUpdatesPerSecond = 1;
  static const int stressUpdatesPerSecond = 5;
  static const int minUpdatesPerSecond = 1;
  static const int maxUpdatesPerSecond = 10;

  /// Price samples retained per stock for charts.
  static const int priceHistoryLength = 120;

  static const int maxOrderQuantity = 1000000;
  static const int maxWatchlistNameLength = 24;
}
