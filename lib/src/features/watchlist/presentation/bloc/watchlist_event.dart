sealed class WatchlistEvent {}

class LoadWatchlists extends WatchlistEvent {}

class SelectWatchlist extends WatchlistEvent {
  final int index;
  SelectWatchlist(this.index);
}

class CreateWatchlist extends WatchlistEvent {
  final String name;
  CreateWatchlist(this.name);
}

class RenameWatchlist extends WatchlistEvent {
  final int index;
  final String newName;
  RenameWatchlist({required this.index, required this.newName});
}

class DeleteWatchlist extends WatchlistEvent {
  final int index;
  DeleteWatchlist(this.index);
}

class AddStocks extends WatchlistEvent {
  final int watchlistIndex;
  final List<String> symbols;
  AddStocks({required this.watchlistIndex, required this.symbols});
}

class RemoveStock extends WatchlistEvent {
  final int watchlistIndex;
  final String symbol;
  RemoveStock({required this.watchlistIndex, required this.symbol});
}

class ReorderStock extends WatchlistEvent {
  final int watchlistIndex;
  final int oldIndex;
  final int newIndex;
  ReorderStock({
    required this.watchlistIndex,
    required this.oldIndex,
    required this.newIndex,
  });
}
