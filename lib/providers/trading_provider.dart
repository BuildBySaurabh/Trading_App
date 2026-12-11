import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/app_exceptions.dart';
import '../models/order.dart';
import '../models/portfolio.dart';
import '../services/trading_service.dart';
import 'market_provider.dart';
import 'storage_provider.dart';

final tradingServiceProvider = Provider<TradingService>(
  (ref) => const TradingService(),
);

/// Owns wallet, holdings and orders. The UI changes them only through here.
class AccountNotifier extends Notifier<Account> {
  bool _busy = false;

  @override
  Account build() => ref.read(storageProvider).loadAccount();

  /// Executes at the latest LTP read from the feed at this moment.
  Future<Order> placeOrder({
    required String orderId,
    required String symbol,
    required OrderSide side,
    required int quantity,
  }) async {
    _acquire();
    try {
      final quote = ref.read(marketServiceProvider).quoteFor(symbol);
      if (quote == null) {
        throw TradeException(
          TradeError.unknownSymbol,
          'Unknown stock $symbol.',
        );
      }
      final result = ref.read(tradingServiceProvider).execute(
            account: state,
            orderId: orderId,
            symbol: symbol,
            side: side,
            quantity: quantity,
            price: quote.ltp,
            timestamp: DateTime.now(),
          );
      // Save first: if storage fails, memory stays unchanged too.
      await ref.read(storageProvider).saveAccount(result.account);
      state = result.account;
      return result.order;
    } finally {
      _busy = false;
    }
  }

  /// Restores the starting balance and clears holdings and orders.
  Future<void> reset() async {
    _acquire();
    try {
      final fresh = Account.initial();
      await ref.read(storageProvider).saveAccount(fresh);
      state = fresh;
    } finally {
      _busy = false;
    }
  }

  void _acquire() {
    if (_busy) {
      throw const TradeException(
        TradeError.submissionInProgress,
        'Your previous order is still being processed.',
      );
    }
    _busy = true;
  }
}

final accountProvider =
    NotifierProvider<AccountNotifier, Account>(AccountNotifier.new);
