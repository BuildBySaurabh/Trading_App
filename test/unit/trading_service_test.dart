import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/errors/app_exceptions.dart';
import 'package:trading_app/models/order.dart';
import 'package:trading_app/models/portfolio.dart';
import 'package:trading_app/services/trading_service.dart';

import '../support/test_helpers.dart';

void main() {
  const service = TradingService();
  var nextId = 0;

  TradeResult trade(
    Account account,
    OrderSide side,
    int quantity,
    String price, {
    String symbol = 'INFY',
    String? id,
  }) =>
      service.execute(
        account: account,
        orderId: id ?? 'o${nextId++}',
        symbol: symbol,
        side: side,
        quantity: quantity,
        price: d(price),
        timestamp: DateTime(2026, 1, 1),
      );

  Matcher failsWith(TradeError error) => throwsA(
        isA<TradeException>().having((e) => e.error, 'error', error),
      );

  test('initial wallet is exactly ₹1,00,000 with nothing held', () {
    final account = Account.initial();
    expect(account.cash, d('100000'));
    expect(account.holdings, isEmpty);
    expect(account.orders, isEmpty);
  });

  test('successful buy debits cash, creates a holding and records it', () {
    final result = trade(Account.initial(), OrderSide.buy, 10, '1685.40');

    expect(result.account.cash, d('83146'));
    expect(result.account.holdings['INFY']!.quantity, 10);
    expect(result.account.holdings['INFY']!.invested, d('16854'));
    expect(result.account.orders.single.value, d('16854'));
    expect(result.order.realisedPnl, isNull);
  });

  test('successful sell credits cash and records realised P&L', () {
    final bought = trade(Account.initial(), OrderSide.buy, 10, '100').account;
    final result = trade(bought, OrderSide.sell, 10, '110.50');

    expect(result.account.cash, d('100105'));
    expect(result.account.holdings, isEmpty);
    expect(result.order.realisedPnl, d('105'));
    expect(result.account.orders.first.side, OrderSide.sell);
  });

  test('buying with insufficient balance is rejected', () {
    expect(
      () => trade(Account.initial(), OrderSide.buy, 100, '1685.40'),
      failsWith(TradeError.insufficientFunds),
    );
  });

  test('spending the whole balance to the paisa is allowed', () {
    final result = trade(Account.initial(), OrderSide.buy, 1000, '100.00');
    expect(result.account.cash, d('0'));
  });

  test('selling more than owned is rejected', () {
    final bought = trade(Account.initial(), OrderSide.buy, 5, '100').account;

    expect(
      () => trade(bought, OrderSide.sell, 6, '100'),
      failsWith(TradeError.insufficientHoldings),
    );
    expect(
      () => trade(bought, OrderSide.sell, 1, '100', symbol: 'TCS'),
      failsWith(TradeError.insufficientHoldings),
    );
  });

  test('zero and negative quantities are rejected', () {
    for (final quantity in [0, -1]) {
      expect(
        () => trade(Account.initial(), OrderSide.buy, quantity, '100'),
        failsWith(TradeError.invalidQuantity),
      );
    }
  });

  test('quantity text must be a positive whole number', () {
    for (final bad in ['', ' ', '0', '-3', '1.5', 'abc', '1e3', '99999999']) {
      expect(TradingService.parseQuantity(bad), isNull, reason: '"$bad"');
    }
    expect(TradingService.parseQuantity(' 25 '), 25);
  });

  test('unknown symbols are rejected', () {
    expect(
      () => trade(Account.initial(), OrderSide.buy, 1, '10', symbol: 'WIPRO'),
      failsWith(TradeError.unknownSymbol),
    );
  });

  test('average price is weighted across multiple buys', () {
    var account = trade(Account.initial(), OrderSide.buy, 10, '100.10').account;
    account = trade(account, OrderSide.buy, 5, '101.35').account;

    final holding = account.holdings['INFY']!;
    expect(holding.quantity, 15);
    expect(holding.invested, d('1507.75'));
    expect(holding.averagePrice, d('100.5167'));
  });

  test('partial sell releases proportional cost and leaves the rest', () {
    var account = trade(Account.initial(), OrderSide.buy, 10, '100.10').account;
    account = trade(account, OrderSide.buy, 5, '101.35').account;
    final result = trade(account, OrderSide.sell, 4, '102.00');

    final holding = result.account.holdings['INFY']!;
    expect(holding.quantity, 11);
    expect(holding.invested, d('1105.68'));
    // Proceeds 408.00 less released cost 402.07.
    expect(result.order.realisedPnl, d('5.93'));
  });

  test('selling in pieces leaves no rounding residue', () {
    var account = trade(Account.initial(), OrderSide.buy, 2, '100.00').account;
    account = trade(account, OrderSide.buy, 1, '100.05').account;
    for (var i = 0; i < 3; i++) {
      account = trade(account, OrderSide.sell, 1, '100.00').account;
    }

    expect(account.holdings, isEmpty);
    expect(account.cash, d('99999.95'));
    final realised = account.orders
        .where((o) => o.side == OrderSide.sell)
        .fold(d('0'), (sum, o) => sum + o.realisedPnl!);
    expect(realised, d('-0.05'));
  });

  test('the same order id cannot execute twice', () {
    final first =
        trade(Account.initial(), OrderSide.buy, 1, '100', id: 'same').account;
    expect(
      () => trade(first, OrderSide.buy, 1, '100', id: 'same'),
      failsWith(TradeError.duplicateOrder),
    );
  });
}
