import '../../domain/models/watchlist.dart';

sealed class WatchlistState {}

class WatchlistInitial extends WatchlistState {}

class WatchlistLoaded extends WatchlistState {
  final List<Watchlist> watchlists;
  final int selectedIndex;

  WatchlistLoaded({required this.watchlists, required this.selectedIndex});

  Watchlist? get selected =>
      watchlists.isNotEmpty && selectedIndex < watchlists.length
          ? watchlists[selectedIndex]
          : null;
}
