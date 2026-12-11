/// Static description of a tradable instrument.
class Stock {
  const Stock(this.symbol, this.name, this.basePricePaise);

  final String symbol;
  final String name;

  /// Simulated previous close, in paise. Seeds the market feed.
  final int basePricePaise;
}
