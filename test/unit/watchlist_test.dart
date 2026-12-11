import 'package:flutter_test/flutter_test.dart';
import 'package:trading_app/core/errors/app_exceptions.dart';
import 'package:trading_app/models/watchlist.dart';
import 'package:trading_app/services/watchlist_service.dart';

void main() {
  const service = WatchlistService();
  final rejected = throwsA(isA<WatchlistException>());

  test('create and delete watchlists', () {
    var lists = service.create(<Watchlist>[], 'a', '  Banks ');
    lists = service.create(lists, 'b', 'Tech');
    expect(lists.map((w) => w.name), ['Banks', 'Tech']);

    lists = service.delete(lists, 'a');
    expect(lists.single.name, 'Tech');
  });

  test('blank, duplicate and over-long names are rejected', () {
    final lists = service.create(<Watchlist>[], 'a', 'Banks');
    expect(() => service.create(lists, 'b', '   '), rejected);
    expect(() => service.create(lists, 'b', 'banks'), rejected);
    expect(() => service.create(lists, 'b', 'x' * 25), rejected);
  });

  test('rename, including a change of letter case only', () {
    var lists = service.create(<Watchlist>[], 'a', 'Banks');
    lists = service.rename(lists, 'a', 'BANKS');
    expect(lists.single.name, 'BANKS');
  });

  test('add, remove and reorder stocks', () {
    var lists = service.create(<Watchlist>[], 'a', 'Mix');
    for (final symbol in ['TCS', 'ITC', 'LT', 'TCS']) {
      lists = service.addSymbol(lists, 'a', symbol);
    }
    expect(lists.single.symbols, ['TCS', 'ITC', 'LT']);

    // Drag the first item to the end, then the last item to the front.
    lists = service.reorder(lists, 'a', 0, 3);
    expect(lists.single.symbols, ['ITC', 'LT', 'TCS']);
    lists = service.reorder(lists, 'a', 2, 0);
    expect(lists.single.symbols, ['TCS', 'ITC', 'LT']);

    lists = service.removeSymbol(lists, 'a', 'ITC');
    expect(lists.single.symbols, ['TCS', 'LT']);
    expect(() => service.addSymbol(lists, 'a', 'WIPRO'), rejected);
  });
}
