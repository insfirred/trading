import 'package:hive_ce/hive_ce.dart';

import '../domain/models/watchlist.dart';
import '../domain/repo/watchlist_repo.dart';

class WatchlistRepoHiveImpl implements WatchlistRepo {
  static const _boxName = 'watchlists';
  static const _key = 'data';

  Future<Box<dynamic>> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box(_boxName);
    }
    return Hive.openBox(_boxName);
  }

  @override
  Future<List<Watchlist>> getWatchlists() async {
    final box = await _openBox();
    final raw = box.get(_key);
    if (raw == null) return [];
    final list = (raw as List).cast<Map<dynamic, dynamic>>();
    return list.map((m) => Watchlist.fromMap(m)).toList();
  }

  @override
  Future<void> saveWatchlists(List<Watchlist> watchlists) async {
    final box = await _openBox();
    final data = watchlists.map((w) => w.toMap()).toList();
    await box.put(_key, data);
  }
}
