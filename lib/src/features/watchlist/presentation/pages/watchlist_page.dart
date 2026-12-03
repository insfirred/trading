import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/mock_market/mock_market.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/models/watchlist.dart';
import '../bloc/watchlist_bloc.dart';
import '../bloc/watchlist_event.dart';
import '../bloc/watchlist_state.dart';
import '../widgets/add_stocks_sheet.dart';
import '../widgets/empty_watchlist.dart';
import '../widgets/rename_delete_dialog.dart';
import '../widgets/watchlist_header.dart';
import '../widgets/watchlist_row.dart';
import '../widgets/watchlist_tabs.dart';

class WatchListPage extends StatefulWidget {
  const WatchListPage({super.key});

  @override
  State<WatchListPage> createState() => _WatchListPageState();
}

class _WatchListPageState extends State<WatchListPage> {
  Map<String, int> _previousPrices = {};

  void _showAddStocksSheet(Watchlist watchlist, int watchlistIndex) {
    showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (_, scrollController) => AddStocksSheet(
          watchlistName: watchlist.name,
          currentSymbols: watchlist.symbols,
        ),
      ),
    ).then((symbols) {
      if (symbols != null && mounted) {
        context.read<WatchlistBloc>().add(
              AddStocks(watchlistIndex: watchlistIndex, symbols: symbols),
            );
      }
    });
  }

  void _showRenameDeleteDialog(
    List<Watchlist> watchlists,
    int index,
  ) {
    showDialog<RenameDeleteResult>(
      context: context,
      builder: (_) => RenameDeleteDialog(
        currentName: watchlists[index].name,
        existingNames: watchlists.map((w) => w.name).toList(),
      ),
    ).then((result) {
      if (result == null || !mounted) return;
      final bloc = context.read<WatchlistBloc>();
      if (result.deleted) {
        bloc.add(DeleteWatchlist(index));
      } else if (result.newName != null) {
        bloc.add(RenameWatchlist(index: index, newName: result.newName!));
      }
    });
  }

  void _showCreateDialog() {
    final controller = TextEditingController();
    showDialog<String>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'New watchlist',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 24,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),
                decoration: const InputDecoration(
                  hintText: 'Watchlist name',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size(0, 41),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final name = controller.text.trim();
                        if (name.isNotEmpty) {
                          Navigator.pop(dialogContext, name);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        foregroundColor: AppColors.textPrimary,
                        minimumSize: const Size(0, 41),
                      ),
                      child: const Text('Create'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).then((name) {
      if (name != null && name.isNotEmpty && mounted) {
        context.read<WatchlistBloc>().add(CreateWatchlist(name));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<WatchlistBloc, WatchlistState>(
          builder: (context, state) {
            if (state is! WatchlistLoaded) {
              return const Center(child: CircularProgressIndicator());
            }

            final watchlists = state.watchlists;
            final selectedIndex = state.selectedIndex;
            final selected = state.selected;

            return Column(
              children: [
                const WatchlistHeader(),
                WatchlistTabs(
                  watchlists: watchlists,
                  selectedIndex: selectedIndex,
                  onSelected: (i) =>
                      context.read<WatchlistBloc>().add(SelectWatchlist(i)),
                  onCreateNew: _showCreateDialog,
                ),
                if (selected == null || watchlists.isEmpty)
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Create a watchlist to get started',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  )
                else ...[
                  _buildListHeader(watchlists, selectedIndex, selected),
                  if (selected.symbols.isEmpty)
                    Expanded(
                      child: EmptyWatchlist(
                        watchlistName: selected.name,
                        onAddStocks: () =>
                            _showAddStocksSheet(selected, selectedIndex),
                      ),
                    )
                  else
                    Expanded(
                      child: _buildStockList(selected, selectedIndex),
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildListHeader(
    List<Watchlist> watchlists,
    int index,
    Watchlist selected,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 12, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '${selected.name} · ${selected.symbols.length} stocks',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          GestureDetector(
            onTap: () => _showRenameDeleteDialog(watchlists, index),
            child: Row(
              children: [
                Text(
                  'Rename / Delete',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Icons.more_horiz,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockList(Watchlist watchlist, int watchlistIndex) {
    final openPrices = MockMarket.initialPrices;

    return StreamBuilder<Map<String, int>>(
      stream: MockMarket.stream,
      builder: (context, snapshot) {
        final prices = snapshot.data ?? MockMarket.initialPrices;
        final previousPrices = Map<String, int>.of(_previousPrices);
        _previousPrices = Map.of(prices);

        return Column(
          children: [
            // Column header
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  const SizedBox(width: 26), // drag handle space
                  Text(
                    'SYMBOL',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const Spacer(),
                  Text(
                    'LTP · CHANGE',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            // Reorderable stock list
            Expanded(
              child: ReorderableListView.builder(
                proxyDecorator: (child, index, animation) {
                  return AnimatedBuilder(
                    animation: animation,
                    builder: (context, child) {
                      return Material(
                        color: AppColors.surfaceHighlight,
                        elevation: 8,
                        shadowColor: Colors.black.withValues(alpha: 0.55),
                        child: child,
                      );
                    },
                    child: child,
                  );
                },
                itemCount: watchlist.symbols.length,
                onReorder: (oldIndex, newIndex) {
                  if (newIndex > oldIndex) newIndex--;
                  context.read<WatchlistBloc>().add(ReorderStock(
                        watchlistIndex: watchlistIndex,
                        oldIndex: oldIndex,
                        newIndex: newIndex,
                      ));
                },
                footer: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Text(
                        'Hold the handle to reorder · Swipe left to remove · Tap to trade',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
                itemBuilder: (context, index) {
                  final symbol = watchlist.symbols[index];
                  final currentPrice = prices[symbol] ?? 0;
                  final openPrice = openPrices[symbol] ?? 0;

                  return Dismissible(
                    key: ValueKey(symbol),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: AppColors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete_outline,
                          color: Colors.white),
                    ),
                    onDismissed: (_) {
                      context.read<WatchlistBloc>().add(RemoveStock(
                            watchlistIndex: watchlistIndex,
                            symbol: symbol,
                          ));
                    },
                    child: WatchlistRow(
                      key: ValueKey(symbol),
                      symbol: symbol,
                      currentPrice: currentPrice,
                      openPrice: openPrice,
                      previousPrice: previousPrices[symbol],
                      onTap: () => context.push('/ticket/$symbol'),
                    ),
                  );
                },
              ),
            ),
            // Add stocks button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () =>
                      _showAddStocksSheet(watchlist, watchlistIndex),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.blue,
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: const Text('+  Add stocks'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
