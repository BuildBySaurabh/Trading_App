import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/utils/formatters.dart';
import 'package:trading_app/models/app_settings.dart';
import 'package:trading_app/models/holding.dart';
import 'package:trading_app/services/portfolio_calculator.dart';

import '../support/test_helpers.dart';

void main() {
  final gain = PortfolioCalculator.value(
    Holding(symbol: 'RELIANCE', quantity: 10, invested: d('29000')),
    d('2945.50'),
  );
  final loss = PortfolioCalculator.value(
    Holding(symbol: 'ITC', quantity: 100, invested: d('48000')),
    d('465.20'),
  );

  test('profit and loss for individual holdings', () {
    expect(gain.currentValue, d('29455'));
    expect(gain.pnl, d('455'));
    expect(gain.pnlPercent, d('1.57'));
    expect(loss.pnl, d('-1480'));
    expect(loss.pnlPercent, d('-3.08'));
  });

  test('portfolio totals', () {
    final summary = PortfolioCalculator.summarise([gain, loss]);
    expect(summary.invested, d('77000'));
    expect(summary.currentValue, d('75975'));
    expect(summary.pnl, d('-1025'));
    expect(summary.pnlPercent, d('-1.33'));
  });

  test('an empty portfolio is all zeroes', () {
    final summary = PortfolioCalculator.summarise([]);
    expect(summary.currentValue, d('0'));
    expect(summary.pnlPercent, d('0'));
  });

  test('sorting by name, value and P&L', () {
    List<String> order(HoldingSort by, {required bool ascending}) =>
        PortfolioCalculator.sort([gain, loss], by, ascending: ascending)
            .map((v) => v.holding.symbol)
            .toList();

    expect(order(HoldingSort.name, ascending: true), ['ITC', 'RELIANCE']);
    expect(
      order(HoldingSort.currentValue, ascending: false),
      ['ITC', 'RELIANCE'],
    );
    expect(order(HoldingSort.pnl, ascending: false), ['RELIANCE', 'ITC']);
  });

  test('rupee formatting uses Indian digit grouping', () {
    expect(Formatters.inr(d('100000')), '₹1,00,000.00');
    expect(Formatters.inr(d('12345678.9')), '₹1,23,45,678.90');
    expect(Formatters.inr(d('-1025'), signed: true), '-₹1,025.00');
    expect(Formatters.inr(d('455'), signed: true), '+₹455.00');
    expect(Formatters.percent(d('-3.08')), '-3.08%');
  });
}
