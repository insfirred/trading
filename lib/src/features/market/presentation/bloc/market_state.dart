sealed class MarketState {}

class MarketInit extends MarketState {}

class MarketLive extends MarketState {
  final Stream<Map<String, int>> stockStream;
  MarketLive({required this.stockStream});
}
