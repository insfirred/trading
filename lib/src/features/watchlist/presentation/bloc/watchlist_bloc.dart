import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/watchlist.dart';
import '../../domain/repo/watchlist_repo.dart';
import 'watchlist_event.dart';
import 'watchlist_state.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  final WatchlistRepo watchlistRepo;

  WatchlistBloc({required this.watchlistRepo}) : super(WatchlistInitial()) {
    on<LoadWatchlists>(_onLoad);
    on<SelectWatchlist>(_onSelect);
    on<CreateWatchlist>(_onCreate);
    on<RenameWatchlist>(_onRename);
    on<DeleteWatchlist>(_onDelete);
    on<AddStocks>(_onAddStocks);
    on<RemoveStock>(_onRemoveStock);
    on<ReorderStock>(_onReorder);
  }

  Future<void> _onLoad(
    LoadWatchlists event,
    Emitter<WatchlistState> emit,
  ) async {
    final watchlists = await watchlistRepo.getWatchlists();
    emit(WatchlistLoaded(watchlists: watchlists, selectedIndex: 0));
  }

  void _onSelect(SelectWatchlist event, Emitter<WatchlistState> emit) {
    final current = state;
    if (current is! WatchlistLoaded) return;
    emit(WatchlistLoaded(
      watchlists: current.watchlists,
      selectedIndex: event.index,
    ));
  }

  Future<void> _onCreate(
    CreateWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    final current = state;
    if (current is! WatchlistLoaded) return;
    final updated = [
      ...current.watchlists,
      Watchlist(name: event.name, symbols: []),
    ];
    await watchlistRepo.saveWatchlists(updated);
    emit(WatchlistLoaded(
      watchlists: updated,
      selectedIndex: updated.length - 1,
    ));
  }

  Future<void> _onRename(
    RenameWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    final current = state;
    if (current is! WatchlistLoaded) return;
    final updated = List<Watchlist>.of(current.watchlists);
    updated[event.index] = updated[event.index].copyWith(name: event.newName);
    await watchlistRepo.saveWatchlists(updated);
    emit(WatchlistLoaded(
      watchlists: updated,
      selectedIndex: current.selectedIndex,
    ));
  }

  Future<void> _onDelete(
    DeleteWatchlist event,
    Emitter<WatchlistState> emit,
  ) async {
    final current = state;
    if (current is! WatchlistLoaded) return;
    final updated = List<Watchlist>.of(current.watchlists);
    updated.removeAt(event.index);
    await watchlistRepo.saveWatchlists(updated);
    final newIndex = current.selectedIndex >= updated.length
        ? (updated.isEmpty ? 0 : updated.length - 1)
        : current.selectedIndex;
    emit(WatchlistLoaded(watchlists: updated, selectedIndex: newIndex));
  }

  Future<void> _onAddStocks(
    AddStocks event,
    Emitter<WatchlistState> emit,
  ) async {
    final current = state;
    if (current is! WatchlistLoaded) return;
    final updated = List<Watchlist>.of(current.watchlists);
    final wl = updated[event.watchlistIndex];
    final newSymbols = List<String>.of(wl.symbols);
    for (final s in event.symbols) {
      if (!newSymbols.contains(s)) newSymbols.add(s);
    }
    // Remove symbols that were unchecked
    newSymbols.removeWhere(
      (s) => !event.symbols.contains(s),
    );
    updated[event.watchlistIndex] = wl.copyWith(symbols: newSymbols);
    await watchlistRepo.saveWatchlists(updated);
    emit(WatchlistLoaded(
      watchlists: updated,
      selectedIndex: current.selectedIndex,
    ));
  }

  Future<void> _onRemoveStock(
    RemoveStock event,
    Emitter<WatchlistState> emit,
  ) async {
    final current = state;
    if (current is! WatchlistLoaded) return;
    final updated = List<Watchlist>.of(current.watchlists);
    final wl = updated[event.watchlistIndex];
    final newSymbols = List<String>.of(wl.symbols)..remove(event.symbol);
    updated[event.watchlistIndex] = wl.copyWith(symbols: newSymbols);
    await watchlistRepo.saveWatchlists(updated);
    emit(WatchlistLoaded(
      watchlists: updated,
      selectedIndex: current.selectedIndex,
    ));
  }

  Future<void> _onReorder(
    ReorderStock event,
    Emitter<WatchlistState> emit,
  ) async {
    final current = state;
    if (current is! WatchlistLoaded) return;
    final updated = List<Watchlist>.of(current.watchlists);
    final wl = updated[event.watchlistIndex];
    final newSymbols = List<String>.of(wl.symbols);
    final item = newSymbols.removeAt(event.oldIndex);
    newSymbols.insert(event.newIndex, item);
    updated[event.watchlistIndex] = wl.copyWith(symbols: newSymbols);
    await watchlistRepo.saveWatchlists(updated);
    emit(WatchlistLoaded(
      watchlists: updated,
      selectedIndex: current.selectedIndex,
    ));
  }
}
