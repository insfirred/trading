class Holding {
  final String symbol;
  final int quantity;
  final int avgCostPaise;

  const Holding({
    required this.symbol,
    required this.quantity,
    required this.avgCostPaise,
  });

  int get investedPaise => quantity * avgCostPaise;

  Map<String, dynamic> toMap() => {
        'symbol': symbol,
        'quantity': quantity,
        'avgCostPaise': avgCostPaise,
      };

  factory Holding.fromMap(Map<dynamic, dynamic> map) => Holding(
        symbol: map['symbol'] as String,
        quantity: map['quantity'] as int,
        avgCostPaise: map['avgCostPaise'] as int,
      );
}

class Order {
  final String id;
  final String symbol;
  final bool isBuy;
  final int quantity;
  final int pricePaise;
  final DateTime timestamp;

  const Order({
    required this.id,
    required this.symbol,
    required this.isBuy,
    required this.quantity,
    required this.pricePaise,
    required this.timestamp,
  });

  int get valuePaise => quantity * pricePaise;

  Map<String, dynamic> toMap() => {
        'id': id,
        'symbol': symbol,
        'isBuy': isBuy,
        'quantity': quantity,
        'pricePaise': pricePaise,
        'timestamp': timestamp.toIso8601String(),
      };

  factory Order.fromMap(Map<dynamic, dynamic> map) => Order(
        id: map['id'] as String,
        symbol: map['symbol'] as String,
        isBuy: map['isBuy'] as bool,
        quantity: map['quantity'] as int,
        pricePaise: map['pricePaise'] as int,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );
}
