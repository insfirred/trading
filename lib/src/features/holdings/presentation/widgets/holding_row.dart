import 'package:flutter/material.dart';

import '../../../../core/portfolio/models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../market/presentation/widgets/market_row.dart';

class HoldingRow extends StatelessWidget {
  final Holding holding;
  final int currentPrice;
  final VoidCallback? onTap;

  const HoldingRow({
    super.key,
    required this.holding,
    required this.currentPrice,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currentValue = holding.quantity * currentPrice;
    final pnl = currentValue - holding.investedPaise;
    final pnlPct = holding.investedPaise > 0
        ? (pnl / holding.investedPaise) * 100
        : 0.0;
    final isPositive = pnl >= 0;
    final pnlColor = isPositive ? AppColors.green : AppColors.red;
    final sign = isPositive ? '+' : '−';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: Column(
          children: [
            // Row 1: Symbol + P&L amount
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  holding.symbol,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '$sign₹${formatPrice(pnl.abs())}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: pnlColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Row 2: qty + avg cost | P&L %
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${holding.quantity} sh · avg ₹${formatPrice(holding.avgCostPaise)}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '$sign${pnlPct.abs().toStringAsFixed(2)}%',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: pnlColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            // Row 3: LTP | Value
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'LTP ${formatPrice(currentPrice)}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  'Value ₹${formatPrice(currentValue)}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
