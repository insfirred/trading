sealed class MarketEvent {}

class StartMarket extends MarketEvent {}

class ChangeTickRate extends MarketEvent {
  final int ticksPerSecond;
  ChangeTickRate({required this.ticksPerSecond});
}
