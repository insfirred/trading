import 'dart:async';
import 'dart:math';

class MockMarket {
  static const initialPrices = {
    'RELIANCE': 293455,
    'TCS': 411230,
    'INFY': 187610,
    'HDFCBANK': 174265,
    'ICICIBANK': 129840,
    'SBIN': 81295,
    'ITC': 46820,
    'LT': 362400,
    'BHARTIARTL': 168975,
    'AXISBANK': 118430,
  };

  static final prices = Map<String, int>.of(initialPrices);
  static final _controller = StreamController<Map<String, int>>.broadcast();
  static final _random = Random();
  static Timer? _timer;
  static int currentTicksPerSecond = 2;

  static Stream<Map<String, int>> get stream => _controller.stream;

  static void start({int ticksPerSecond = 2}) {
    currentTicksPerSecond = ticksPerSecond;
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: 1000 ~/ ticksPerSecond), (
      _,
    ) {
      // updates the prices by -5, -10, -15, 0, 5, 10, 15
      // max() prevents the price to reach 0 or negative
      prices.updateAll(
        (stock, price) => max(price + (_random.nextInt(7) - 3) * 5, 5),
      );
      _controller.add(Map.of(prices));
    });
  }

  void stop() => _timer?.cancel();
}
