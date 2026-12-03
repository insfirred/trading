import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'src/core/mock_market/mock_market.dart';
import 'src/core/router/app_router.dart';
import 'src/core/theme/app_theme.dart';
import 'src/features/market/data/market_repo_mock_impl.dart';
import 'src/features/market/domain/repo/market_repo.dart';
import 'src/features/market/presentation/bloc/market_bloc.dart';
import 'src/features/market/presentation/bloc/market_event.dart';
import 'src/features/splash/presentation/bloc/splash_bloc.dart';
import 'src/features/splash/presentation/bloc/splash_event.dart';

void main() {
  final marketRepo = MarketRepoMockImpl();
  MockMarket.start(ticksPerSecond: 5);
  runApp(TradingApp(marketRepo: marketRepo));
}

class TradingApp extends StatelessWidget {
  const TradingApp({super.key, required this.marketRepo});

  final MarketRepo marketRepo;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => SplashBloc()..add(NavigateToApp())),
        BlocProvider(
          create:
              (context) =>
                  MarketBloc(marketRepo: marketRepo)..add(StartMarket()),
        ),

        // BlocProvider(create: (context) => SplashBloc()),
        // BlocProvider(create: (context) => SplashBloc())
      ],
      child: MaterialApp.router(
        title: 'Trading App',
        theme: AppTheme.theme,
        routerConfig: appRouter,
      ),
    );
  }
}
