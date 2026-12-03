import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/mock_market/mock_market.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/market_bloc.dart';
import '../bloc/market_event.dart';
import '../bloc/market_state.dart';
import '../widgets/breadth_bar.dart';
import '../widgets/market_header.dart';
import '../widgets/market_row.dart';
import '../widgets/tick_rate_bar.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  Map<String, int> _previousPrices = {};
  int _selectedTickRate = MockMarket.currentTicksPerSecond;

  void _onTickRateChanged(int rate) {
    setState(() => _selectedTickRate = rate);
    context.read<MarketBloc>().add(ChangeTickRate(ticksPerSecond: rate));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const MarketHeader(),
            TickRateBar(
              selectedRate: _selectedTickRate,
              onRateChanged: _onTickRateChanged,
            ),
            Expanded(
              child: BlocBuilder<MarketBloc, MarketState>(
                builder: (context, state) {
                  if (state is! MarketLive) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  return StreamBuilder<Map<String, int>>(
                    stream: state.stockStream,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      final prices = snapshot.data!;
                      final openPrices = MockMarket.initialPrices;
                      final symbols = openPrices.keys.toList();

                      // Compute breadth
                      var advancing = 0;
                      var declining = 0;
                      for (final symbol in symbols) {
                        final current = prices[symbol] ?? 0;
                        final open = openPrices[symbol] ?? 0;
                        if (current > open) {
                          advancing++;
                        } else if (current < open) {
                          declining++;
                        }
                      }

                      final previousPrices =
                          Map<String, int>.of(_previousPrices);
                      _previousPrices = Map.of(prices);

                      return Column(
                        children: [
                          BreadthBar(
                            advancing: advancing,
                            declining: declining,
                          ),
                          _buildTableHeader(context),
                          Expanded(
                            child: ListView.builder(
                              itemCount: symbols.length,
                              itemBuilder: (context, index) {
                                final symbol = symbols[index];
                                return GestureDetector(
                                  onTap: () => context.push('/ticket/$symbol'),
                                  child: MarketRow(
                                    key: ValueKey(symbol),
                                    symbol: symbol,
                                    currentPrice: prices[symbol] ?? 0,
                                    openPrice: openPrices[symbol] ?? 0,
                                    previousPrice: previousPrices[symbol],
                                  ),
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
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall!;

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('SYMBOL', style: style)),
          SizedBox(
            width: 98,
            child: Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text('LTP', style: style),
              ),
            ),
          ),
          SizedBox(
            width: 62,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('CHG', style: style),
            ),
          ),
          SizedBox(
            width: 62,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('CHG %', style: style),
            ),
          ),
        ],
      ),
    );
  }
}
