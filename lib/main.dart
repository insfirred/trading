import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

import 'src/core/mock_market/mock_market.dart';
import 'src/core/portfolio/portfolio_bloc.dart';
import 'src/core/portfolio/portfolio_repo_hive_impl.dart';
import 'src/core/router/app_router.dart';
import 'src/core/theme/app_theme.dart';
import 'src/features/market/data/market_repo_mock_impl.dart';
import 'src/features/market/domain/repo/market_repo.dart';
import 'src/features/market/presentation/bloc/market_bloc.dart';
import 'src/features/market/presentation/bloc/market_event.dart';
import 'src/features/splash/presentation/bloc/splash_bloc.dart';
import 'src/features/splash/presentation/bloc/splash_event.dart';
import 'src/features/watchlist/data/watchlist_repo_hive_impl.dart';
import 'src/features/watchlist/presentation/bloc/watchlist_bloc.dart';
import 'src/features/watchlist/presentation/bloc/watchlist_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final marketRepo = MarketRepoMockImpl();
  final watchlistRepo = WatchlistRepoHiveImpl();
  final portfolioRepo = PortfolioRepoHiveImpl();

  MockMarket.start(ticksPerSecond: 5);
  runApp(
    TradingApp(
      marketRepo: marketRepo,
      watchlistRepo: watchlistRepo,
      portfolioRepo: portfolioRepo,
    ),
  );
}

class TradingApp extends StatelessWidget {
  const TradingApp({
    super.key,
    required this.marketRepo,
    required this.watchlistRepo,
    required this.portfolioRepo,
  });

  final MarketRepo marketRepo;
  final WatchlistRepoHiveImpl watchlistRepo;
  final PortfolioRepoHiveImpl portfolioRepo;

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
        BlocProvider(
          create:
              (context) =>
                  WatchlistBloc(watchlistRepo: watchlistRepo)
                    ..add(LoadWatchlists()),
        ),
        BlocProvider(
          create:
              (context) =>
                  PortfolioBloc(repo: portfolioRepo)..add(LoadPortfolio()),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Moon Stocks',
        theme: AppTheme.theme,
        routerConfig: appRouter,
      ),
    );
  }
}
