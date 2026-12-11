import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/market_quote.dart';
import '../services/market_data_service.dart';
import 'storage_provider.dart';

/// The one market feed for the whole app.
final marketServiceProvider = Provider<MarketDataService>((ref) {
  final settings = ref.read(storageProvider).loadSettings();
  final service = MarketDataService(
    updatesPerSecond: settings.updatesPerSecond,
  )..start();
  ref.onDispose(service.dispose);
  return service;
});

class MarketNotifier extends Notifier<Map<String, MarketQuote>> {
  @override
  Map<String, MarketQuote> build() {
    final service = ref.watch(marketServiceProvider);
    final subscription = service.updates.listen((quotes) => state = quotes);
    ref.onDispose(subscription.cancel);
    return service.snapshot;
  }
}

final marketProvider =
    NotifierProvider<MarketNotifier, Map<String, MarketQuote>>(
  MarketNotifier.new,
);

/// Subscribe to a single stock so other stocks do not trigger rebuilds.
final quoteProvider = Provider.family<MarketQuote, String>(
  (ref, symbol) => ref.watch(marketProvider.select((m) => m[symbol]!)),
);
