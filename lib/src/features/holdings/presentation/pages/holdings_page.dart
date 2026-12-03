import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/mock_market/mock_market.dart';
import '../../../../core/portfolio/models.dart';
import '../../../../core/portfolio/portfolio_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/holding_row.dart';
import '../widgets/holdings_header.dart';
import '../widgets/portfolio_summary.dart';

enum SortMode { pnl, symbol, value }

class HoldingsPage extends StatefulWidget {
  const HoldingsPage({super.key});

  @override
  State<HoldingsPage> createState() => _HoldingsPageState();
}

class _HoldingsPageState extends State<HoldingsPage> {
  SortMode _sortMode = SortMode.pnl;

  List<Holding> _sortHoldings(
    List<Holding> holdings,
    Map<String, int> prices,
  ) {
    final sorted = List<Holding>.of(holdings);
    switch (_sortMode) {
      case SortMode.pnl:
        sorted.sort((a, b) {
          final pnlA =
              a.quantity * (prices[a.symbol] ?? 0) - a.investedPaise;
          final pnlB =
              b.quantity * (prices[b.symbol] ?? 0) - b.investedPaise;
          return pnlB.compareTo(pnlA); // descending
        });
      case SortMode.symbol:
        sorted.sort((a, b) => a.symbol.compareTo(b.symbol));
      case SortMode.value:
        sorted.sort((a, b) {
          final valA = a.quantity * (prices[a.symbol] ?? 0);
          final valB = b.quantity * (prices[b.symbol] ?? 0);
          return valB.compareTo(valA); // descending
        });
    }
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<PortfolioBloc, PortfolioState>(
          builder: (context, pState) {
            Map<String, Holding> holdingsMap = {};
            if (pState is PortfolioLoaded) {
              holdingsMap = pState.holdings;
            } else if (pState is OrderPlaced) {
              holdingsMap = pState.holdings;
            }

            if (holdingsMap.isEmpty) {
              return _buildEmptyState(context);
            }

            return StreamBuilder<Map<String, int>>(
              stream: MockMarket.stream,
              builder: (context, snapshot) {
                final prices = snapshot.data ?? MockMarket.initialPrices;
                final holdings = holdingsMap.values.toList();
                final sorted = _sortHoldings(holdings, prices);

                // Compute aggregates
                int totalInvested = 0;
                int totalCurrentValue = 0;
                for (final h in holdings) {
                  totalInvested += h.investedPaise;
                  totalCurrentValue +=
                      h.quantity * (prices[h.symbol] ?? 0);
                }
                final totalPnl = totalCurrentValue - totalInvested;

                return Column(
                  children: [
                    HoldingsHeader(positionCount: holdings.length),
                    PortfolioSummary(
                      totalPnlPaise: totalPnl,
                      investedPaise: totalInvested,
                      currentValuePaise: totalCurrentValue,
                    ),
                    _buildSortBar(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: sorted.length,
                        itemBuilder: (context, index) {
                          final holding = sorted[index];
                          return HoldingRow(
                            key: ValueKey(holding.symbol),
                            holding: holding,
                            currentPrice:
                                prices[holding.symbol] ?? 0,
                            onTap: () =>
                                context.push('/ticket/${holding.symbol}'),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildSortBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: [
          Text(
            'Sort',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(width: 8),
          _sortChip('P&L ↓', SortMode.pnl),
          const SizedBox(width: 8),
          _sortChip('Symbol', SortMode.symbol),
          const SizedBox(width: 8),
          _sortChip('Value', SortMode.value),
        ],
      ),
    );
  }

  Widget _sortChip(String label, SortMode mode) {
    final isSelected = _sortMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _sortMode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blueBadge : Colors.transparent,
          border: isSelected ? null : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? AppColors.blue : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        HoldingsHeader(positionCount: 0),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.work_outline_rounded,
                      size: 32,
                      color: AppColors.blue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No holdings yet',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Buy from Market or any watchlist and your positions appear here with live P&L.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => context.go('/market'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        foregroundColor: AppColors.textPrimary,
                      ),
                      child: const Text('Browse market'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
