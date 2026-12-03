import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../market/presentation/widgets/market_row.dart';

class PortfolioSummary extends StatelessWidget {
  final int totalPnlPaise;
  final int investedPaise;
  final int currentValuePaise;

  const PortfolioSummary({
    super.key,
    required this.totalPnlPaise,
    required this.investedPaise,
    required this.currentValuePaise,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = totalPnlPaise >= 0;
    final pnlColor = isPositive ? AppColors.green : AppColors.red;
    final sign = isPositive ? '+' : '−';
    final pnlPct = investedPaise > 0
        ? (totalPnlPaise / investedPaise) * 100
        : 0.0;
    final pctSign = isPositive ? '+' : '−';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOTAL P&L',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '$sign₹${formatPrice(totalPnlPaise.abs())}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: pnlColor,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? AppColors.greenBadge
                        : AppColors.redFlash,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$pctSign${pnlPct.abs().toStringAsFixed(2)}%',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: pnlColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: AppColors.border, height: 1),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invested',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '₹${formatPrice(investedPaise)}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current value',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '₹${formatPrice(currentValuePaise)}',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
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
