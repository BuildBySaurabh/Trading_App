import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/index_calculator.dart';
import 'market_provider.dart';

/// Simulated NIFTY 50 and SENSEX, recalculated from the shared feed.
final marketIndicesProvider = Provider<List<MarketIndex>>((ref) {
  final quotes = ref.watch(marketProvider);
  return [IndexCalculator.nifty(quotes), IndexCalculator.sensex(quotes)];
});
