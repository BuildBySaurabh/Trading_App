import '../../models/stock.dart';

/// The only instruments the app knows about.
abstract final class StockCatalog {
  static const List<Stock> all = [
    Stock('RELIANCE', 'Reliance Industries', 294550),
    Stock('TCS', 'Tata Consultancy Services', 389025),
    Stock('INFY', 'Infosys', 168540),
    Stock('HDFCBANK', 'HDFC Bank', 172065),
    Stock('ICICIBANK', 'ICICI Bank', 124530),
    Stock('SBIN', 'State Bank of India', 82575),
    Stock('ITC', 'ITC Limited', 46520),
    Stock('LT', 'Larsen & Toubro', 362080),
    Stock('BHARTIARTL', 'Bharti Airtel', 158045),
    Stock('AXISBANK', 'Axis Bank', 116090),
  ];

  static Stock? find(String symbol) {
    for (final stock in all) {
      if (stock.symbol == symbol) return stock;
    }
    return null;
  }

  static bool contains(String symbol) => find(symbol) != null;

  /// Case-insensitive match on symbol or company name. Symbols that start
  /// with the query come first, then other symbol matches, then name matches.
  /// Catalog order is kept within each group.
  static List<Stock> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;

    int rank(Stock s) {
      final symbol = s.symbol.toLowerCase();
      if (symbol.startsWith(q)) return 0;
      if (symbol.contains(q)) return 1;
      if (s.name.toLowerCase().contains(q)) return 2;
      return 3;
    }

    final matches = all.where((s) => rank(s) < 3).toList();
    // List.sort is not stable, so break ties by catalog position.
    matches.sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : all.indexOf(a).compareTo(all.indexOf(b));
    });
    return matches;
  }
}
