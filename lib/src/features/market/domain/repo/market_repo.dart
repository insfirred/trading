abstract class MarketRepo {
  /// Returns a stream of Map in which stocks are mapped to their prices
  Stream<Map<String, int>> streamStocks();
}
