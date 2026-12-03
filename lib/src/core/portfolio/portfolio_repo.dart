import 'models.dart';

abstract class PortfolioRepo {
  Future<int> getBalance();
  Future<void> saveBalance(int balancePaise);
  Future<Map<String, Holding>> getHoldings();
  Future<void> saveHoldings(Map<String, Holding> holdings);
  Future<List<Order>> getOrders();
  Future<void> saveOrders(List<Order> orders);
}
