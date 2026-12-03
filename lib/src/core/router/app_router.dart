import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/holdings/presentation/pages/holdings_page.dart';
import '../../features/market/presentation/pages/market_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/ticket/presentation/pages/ticket_page.dart';
import '../../features/watchlist/presentation/pages/watchlist_page.dart';
import 'main_shell_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: RouteNames.splash,
      builder: (context, state) => const SplashPage(),
    ),

    // Ticket route (full screen, outside shell)
    GoRoute(
      parentNavigatorKey: _rootNavigatorKey,
      path: '${RouteNames.ticket}/:symbol',
      builder: (context, state) {
        final symbol = state.pathParameters['symbol']!;
        return TicketPage(symbol: symbol);
      },
    ),

    StatefulShellRoute.indexedStack(
      builder:
          (context, state, navigationShell) =>
              MainShellPage(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.market,
              builder: (context, state) => MarketPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.watchlist,
              builder: (context, state) => const WatchListPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: RouteNames.holdings,
              builder: (context, state) => const HoldingsPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);

class RouteNames {
  RouteNames._();

  static const String splash = "/";
  static const String market = "/market";
  static const String watchlist = "/watchlist";
  static const String holdings = "/holdings";
  static const String ticket = "/ticket";
}
