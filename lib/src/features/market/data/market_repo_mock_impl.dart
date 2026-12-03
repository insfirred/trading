import '../../../core/mock_market/mock_market.dart';
import '../domain/repo/market_repo.dart';

class MarketRepoMockImpl implements MarketRepo {
  @override
  Stream<Map<String, int>> streamStocks() {
    return MockMarket.stream;
  }
}
