import 'dart:async';
import 'dart:collection';
import 'dart:math';

import '../core/constants/app_constants.dart';
import '../core/constants/stock_catalog.dart';
import '../core/utils/money.dart';
import '../models/market_quote.dart';
import '../models/stock.dart';

/// The single source of market prices.
///
/// One timer drives every instrument: each tick moves all stocks and publishes
/// one snapshot, so `updatesPerSecond` is the per-stock update rate. Prices
/// follow a mean-reverting random walk on a ₹0.05 tick grid, bounded to ±10%
/// of the previous close.
class MarketDataService {
  MarketDataService({
    List<Stock> stocks = StockCatalog.all,
    Random? random,
    int updatesPerSecond = AppConstants.normalUpdatesPerSecond,
  })  : _random = random ?? Random(),
        _updatesPerSecond = _clampRate(updatesPerSecond) {
    for (final stock in stocks) {
      _instruments[stock.symbol] = _seed(stock);
    }
    _snapshot = _buildSnapshot();
  }

  static const int _tickSizePaise = 5;
  static const double _volatilityPerSecond = 0.0005;
  static const double _reversionPerSecond = 0.01;
  static const int _warmUpSamples = 60;

  final Random _random;
  final Map<String, _Instrument> _instruments = {};
  final StreamController<Map<String, MarketQuote>> _controller =
      StreamController<Map<String, MarketQuote>>.broadcast(sync: true);

  late Map<String, MarketQuote> _snapshot;
  Timer? _timer;
  int _updatesPerSecond;
  int _tickCount = 0;

  /// Emits a complete snapshot after every tick.
  Stream<Map<String, MarketQuote>> get updates => _controller.stream;

  Map<String, MarketQuote> get snapshot => _snapshot;

  /// The latest quote. Order execution reads this directly.
  MarketQuote? quoteFor(String symbol) => _snapshot[symbol];

  int get updatesPerSecond => _updatesPerSecond;
  int get tickCount => _tickCount;
  bool get isRunning => _timer != null;

  void start() {
    if (_timer != null || _controller.isClosed) return;
    _timer = Timer.periodic(
      Duration(microseconds: Duration.microsecondsPerSecond ~/ _updatesPerSecond),
      (_) => tick(),
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Takes effect immediately, without recreating the service.
  void setUpdatesPerSecond(int value) {
    final rate = _clampRate(value);
    if (rate == _updatesPerSecond) return;
    _updatesPerSecond = rate;
    if (isRunning) {
      stop();
      start();
    }
  }

  /// Advances every instrument by one step and publishes the result.
  void tick() {
    if (_controller.isClosed) return;
    for (final instrument in _instruments.values) {
      _move(instrument, _updatesPerSecond);
    }
    _tickCount++;
    _snapshot = _buildSnapshot();
    _controller.add(_snapshot);
  }

  void dispose() {
    stop();
    _controller.close();
  }

  static int _clampRate(int value) => value.clamp(
        AppConstants.minUpdatesPerSecond,
        AppConstants.maxUpdatesPerSecond,
      );

  _Instrument _seed(Stock stock) {
    final close = stock.basePricePaise;
    // Open within ±1.5% of the close so the board starts with gainers and losers.
    final offset = (_random.nextDouble() - 0.5) * 0.03;
    final opening =
        ((close * (1 + offset)) / _tickSizePaise).round() * _tickSizePaise;
    final instrument = _Instrument(stock.symbol, close, opening);
    for (var i = 0; i < _warmUpSamples; i++) {
      _move(instrument, 1);
    }
    return instrument;
  }

  void _move(_Instrument i, int rate) {
    // Scale by the rate so stress mode updates more often without becoming
    // proportionally more volatile.
    final shock = _gaussian() * _volatilityPerSecond / sqrt(rate);
    final reversion =
        (i.close - i.price) / i.close * _reversionPerSecond / rate;
    var steps = ((shock + reversion) * i.price / _tickSizePaise).round();
    if (steps == 0) steps = _random.nextBool() ? 1 : -1;

    final lower = (i.close * 0.9 / _tickSizePaise).ceil() * _tickSizePaise;
    final upper = (i.close * 1.1 / _tickSizePaise).floor() * _tickSizePaise;
    var next = i.price + steps * _tickSizePaise;
    if (next > upper) next = i.price - _tickSizePaise;
    if (next < lower) next = i.price + _tickSizePaise;

    i.previous = i.price;
    i.price = next;
    i.history.addLast(next / 100);
    if (i.history.length > AppConstants.priceHistoryLength) {
      i.history.removeFirst();
    }
  }

  /// Standard normal sample (Box-Muller).
  double _gaussian() {
    final u1 = 1 - _random.nextDouble();
    final u2 = _random.nextDouble();
    return sqrt(-2 * log(u1)) * cos(2 * pi * u2);
  }

  Map<String, MarketQuote> _buildSnapshot() {
    final now = DateTime.now();
    return Map.unmodifiable({
      for (final i in _instruments.values)
        i.symbol: MarketQuote(
          symbol: i.symbol,
          ltp: Money.fromPaise(i.price),
          previousPrice: Money.fromPaise(i.previous),
          previousClose: Money.fromPaise(i.close),
          history: List<double>.unmodifiable(i.history),
          updatedAt: now,
        ),
    });
  }
}

class _Instrument {
  _Instrument(this.symbol, this.close, this.price) : previous = price;

  final String symbol;
  final int close;
  int price;
  int previous;
  final ListQueue<double> history = ListQueue<double>();
}
