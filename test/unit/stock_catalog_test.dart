import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/constants/stock_catalog.dart';

List<String> symbols(String query) =>
    StockCatalog.search(query).map((s) => s.symbol).toList();

void main() {
  test('the catalog holds exactly the ten assigned stocks', () {
    expect(symbols(''), [
      'RELIANCE',
      'TCS',
      'INFY',
      'HDFCBANK',
      'ICICIBANK',
      'SBIN',
      'ITC',
      'LT',
      'BHARTIARTL',
      'AXISBANK',
    ]);
  });

  test('search ignores case and surrounding spaces', () {
    expect(symbols(' tcs '), ['TCS']);
    expect(symbols('Infosys'), ['INFY']);
    expect(symbols('state bank'), ['SBIN']);
  });

  test('symbol prefix matches rank before other matches', () {
    // ICICIBANK is the only symbol starting with "ic". A company name that
    // merely contains it ("Services") ranks after it.
    expect(symbols('ic').first, 'ICICIBANK');
    // "i" starts INFY, ICICIBANK and ITC, which come before the rest.
    final result = symbols('i');
    expect(result.take(3), ['INFY', 'ICICIBANK', 'ITC']);
  });

  test('a query that matches in several ways lists every stock once', () {
    final bank = symbols('bank');
    expect(bank, containsAll(['HDFCBANK', 'ICICIBANK', 'AXISBANK', 'SBIN']));
    expect(bank.toSet(), hasLength(bank.length));
  });

  test('unmatched text finds nothing', () {
    expect(symbols('zzz'), isEmpty);
  });
}
