import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/mock_market/mock_market.dart';
import '../../domain/repo/market_repo.dart';
import 'market_event.dart';
import 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final MarketRepo marketRepo;

  MarketBloc({required this.marketRepo}) : super(MarketInit()) {
    on<StartMarket>((event, emit) {
      final stream = marketRepo.streamStocks();
      emit(MarketLive(stockStream: stream));
    });

    on<ChangeTickRate>((event, emit) {
      MockMarket.start(ticksPerSecond: event.ticksPerSecond);
    });
  }
}
