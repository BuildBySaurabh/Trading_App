enum TradeError {
  invalidQuantity,
  unknownSymbol,
  invalidPrice,
  insufficientFunds,
  insufficientHoldings,
  duplicateOrder,
  submissionInProgress,
}

class TradeException implements Exception {
  const TradeException(this.error, this.message);

  final TradeError error;
  final String message;

  @override
  String toString() => message;
}

class WatchlistException implements Exception {
  const WatchlistException(this.message);

  final String message;

  @override
  String toString() => message;
}
