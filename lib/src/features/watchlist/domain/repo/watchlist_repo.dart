import '../models/watchlist.dart';

abstract class WatchlistRepo {
  Future<List<Watchlist>> getWatchlists();
  Future<void> saveWatchlists(List<Watchlist> watchlists);
}
