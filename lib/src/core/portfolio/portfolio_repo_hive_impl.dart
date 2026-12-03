import 'package:hive_ce/hive_ce.dart';

import 'models.dart';
import 'portfolio_repo.dart';

class PortfolioRepoHiveImpl implements PortfolioRepo {
  static const _boxName = 'portfolio';
  static const _balanceKey = 'balance';
  static const _holdingsKey = 'holdings';
  static const _ordersKey = 'orders';
  static const int defaultBalance = 48231050; // ₹4,82,310.50

  Future<Box<dynamic>> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) return Hive.box(_boxName);
    return Hive.openBox(_boxName);
  }

  @override
  Future<int> getBalance() async {
    final box = await _openBox();
    return box.get(_balanceKey, defaultValue: defaultBalance) as int;
  }

  @override
  Future<void> saveBalance(int balancePaise) async {
    final box = await _openBox();
    await box.put(_balanceKey, balancePaise);
  }

  @override
  Future<Map<String, Holding>> getHoldings() async {
    final box = await _openBox();
    final raw = box.get(_holdingsKey);
    if (raw == null) return {};
    final map = (raw as Map).cast<String, dynamic>();
    return map.map(
      (k, v) => MapEntry(k, Holding.fromMap(v as Map<dynamic, dynamic>)),
    );
  }

  @override
  Future<void> saveHoldings(Map<String, Holding> holdings) async {
    final box = await _openBox();
    await box.put(
      _holdingsKey,
      holdings.map((k, v) => MapEntry(k, v.toMap())),
    );
  }

  @override
  Future<List<Order>> getOrders() async {
    final box = await _openBox();
    final raw = box.get(_ordersKey);
    if (raw == null) return [];
    return (raw as List)
        .cast<Map<dynamic, dynamic>>()
        .map((m) => Order.fromMap(m))
        .toList();
  }

  @override
  Future<void> saveOrders(List<Order> orders) async {
    final box = await _openBox();
    await box.put(_ordersKey, orders.map((o) => o.toMap()).toList());
  }
}
