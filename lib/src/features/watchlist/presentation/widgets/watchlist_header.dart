import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/portfolio/portfolio_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../market/presentation/widgets/market_row.dart';

class WatchlistHeader extends StatelessWidget {
  const WatchlistHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            'Watchlists',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          BlocBuilder<PortfolioBloc, PortfolioState>(
            builder: (context, state) {
              int balance = 0;
              if (state is PortfolioLoaded) {
                balance = state.balancePaise;
              } else if (state is OrderPlaced) {
                balance = state.balancePaise;
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Available',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '₹${formatPrice(balance)}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
