import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/portfolio/models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../market/presentation/widgets/market_row.dart';

class OrderConfirmationPage extends StatelessWidget {
  final Order order;
  final int balancePaise;
  final int holdingQty;
  final int holdingAvgCost;

  const OrderConfirmationPage({
    super.key,
    required this.order,
    required this.balancePaise,
    required this.holdingQty,
    required this.holdingAvgCost,
  });

  @override
  Widget build(BuildContext context) {
    final t = order.timestamp;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final timeStr =
        '${t.day.toString().padLeft(2, '0')} ${months[t.month - 1]}, '
        '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:${t.second.toString().padLeft(2, '0')}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 48),
            // Success icon
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_outline,
                size: 32,
                color: AppColors.green,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Order executed',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${order.isBuy ? 'Bought' : 'Sold'} ${order.quantity} ${order.symbol} at ₹${formatPrice(order.pricePaise)}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 24),
            // Order details card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    _row('Order ID', order.id),
                    const SizedBox(height: 12),
                    _row(
                      'Side',
                      order.isBuy ? 'Buy' : 'Sell',
                      valueColor: order.isBuy ? AppColors.green : AppColors.red,
                    ),
                    const SizedBox(height: 12),
                    _row('Quantity', '${order.quantity}'),
                    const SizedBox(height: 12),
                    _row('Fill price (LTP at submit)',
                        '₹${formatPrice(order.pricePaise)}'),
                    const SizedBox(height: 12),
                    _row(
                      'Order value',
                      '₹${formatPrice(order.valuePaise)}',
                      valueBold: true,
                    ),
                    const SizedBox(height: 12),
                    _row('Time', '$timeStr IST'),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(color: AppColors.border, height: 1),
                    ),
                    _row('Wallet balance', '₹${formatPrice(balancePaise)}'),
                    const SizedBox(height: 12),
                    _row(
                      '${order.symbol} holding',
                      holdingQty > 0
                          ? '$holdingQty sh · avg ₹${formatPrice(holdingAvgCost)}'
                          : 'None',
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            // Buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // pop confirmation
                    Navigator.of(context).pop(); // pop ticket
                    // GoRouter shell is now visible; switch to holdings tab
                    GoRouter.of(context).go('/holdings');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    foregroundColor: AppColors.textPrimary,
                  ),
                  child: const Text('View holdings'),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 34),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                  ),
                  child: const Text('Done'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value,
      {bool valueBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: valueBold ? 16 : 14,
            fontWeight: valueBold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor ?? AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
