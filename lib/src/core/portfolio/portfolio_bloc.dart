import 'package:flutter_bloc/flutter_bloc.dart';

import 'models.dart';
import 'portfolio_repo.dart';

// Events
sealed class PortfolioEvent {}

class LoadPortfolio extends PortfolioEvent {}

class PlaceOrder extends PortfolioEvent {
  final String symbol;
  final bool isBuy;
  final int quantity;
  final int pricePaise;

  PlaceOrder({
    required this.symbol,
    required this.isBuy,
    required this.quantity,
    required this.pricePaise,
  });
}

// States
sealed class PortfolioState {}

class PortfolioInitial extends PortfolioState {}

class PortfolioLoaded extends PortfolioState {
  final int balancePaise;
  final Map<String, Holding> holdings;
  final List<Order> orders;

  PortfolioLoaded({
    required this.balancePaise,
    required this.holdings,
    required this.orders,
  });

  int heldQty(String symbol) => holdings[symbol]?.quantity ?? 0;
}

class OrderPlaced extends PortfolioState {
  final Order order;
  final int balancePaise;
  final Map<String, Holding> holdings;
  final List<Order> orders;

  OrderPlaced({
    required this.order,
    required this.balancePaise,
    required this.holdings,
    required this.orders,
  });

  int heldQty(String symbol) => holdings[symbol]?.quantity ?? 0;
}

// BLoC
class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final PortfolioRepo repo;

  PortfolioBloc({required this.repo}) : super(PortfolioInitial()) {
    on<LoadPortfolio>(_onLoad);
    on<PlaceOrder>(_onPlaceOrder);
  }

  Future<void> _onLoad(
    LoadPortfolio event,
    Emitter<PortfolioState> emit,
  ) async {
    final balance = await repo.getBalance();
    final holdings = await repo.getHoldings();
    final orders = await repo.getOrders();
    emit(PortfolioLoaded(
      balancePaise: balance,
      holdings: holdings,
      orders: orders,
    ));
  }

  Future<void> _onPlaceOrder(
    PlaceOrder event,
    Emitter<PortfolioState> emit,
  ) async {
    int balance;
    Map<String, Holding> holdings;
    List<Order> orders;

    final current = state;
    if (current is PortfolioLoaded) {
      balance = current.balancePaise;
      holdings = Map.of(current.holdings);
      orders = List.of(current.orders);
    } else if (current is OrderPlaced) {
      balance = current.balancePaise;
      holdings = Map.of(current.holdings);
      orders = List.of(current.orders);
    } else {
      return;
    }

    final orderValue = event.quantity * event.pricePaise;

    if (event.isBuy) {
      if (orderValue > balance) return;
      balance -= orderValue;

      final existing = holdings[event.symbol];
      if (existing != null) {
        final totalQty = existing.quantity + event.quantity;
        final totalCost =
            existing.investedPaise + orderValue;
        holdings[event.symbol] = Holding(
          symbol: event.symbol,
          quantity: totalQty,
          avgCostPaise: totalCost ~/ totalQty,
        );
      } else {
        holdings[event.symbol] = Holding(
          symbol: event.symbol,
          quantity: event.quantity,
          avgCostPaise: event.pricePaise,
        );
      }
    } else {
      // Sell
      final existing = holdings[event.symbol];
      if (existing == null || event.quantity > existing.quantity) return;

      balance += orderValue;
      final newQty = existing.quantity - event.quantity;
      if (newQty == 0) {
        holdings.remove(event.symbol);
      } else {
        holdings[event.symbol] = Holding(
          symbol: event.symbol,
          quantity: newQty,
          avgCostPaise: existing.avgCostPaise,
        );
      }
    }

    final now = DateTime.now();
    final orderId =
        'ORD-${now.year}${_pad(now.month)}${_pad(now.day)}-${_pad(now.hour)}${_pad(now.minute)}';
    final order = Order(
      id: orderId,
      symbol: event.symbol,
      isBuy: event.isBuy,
      quantity: event.quantity,
      pricePaise: event.pricePaise,
      timestamp: now,
    );
    orders.insert(0, order);

    await repo.saveBalance(balance);
    await repo.saveHoldings(holdings);
    await repo.saveOrders(orders);

    emit(OrderPlaced(
      order: order,
      balancePaise: balance,
      holdings: holdings,
      orders: orders,
    ));

    // Re-emit loaded state so subsequent screens see clean state
    emit(PortfolioLoaded(
      balancePaise: balance,
      holdings: holdings,
      orders: orders,
    ));
  }

  String _pad(int n) => n.toString().padLeft(2, '0');
}
