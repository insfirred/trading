import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class TickRateBar extends StatelessWidget {
  final int selectedRate;
  final ValueChanged<int> onRateChanged;

  const TickRateBar({
    super.key,
    required this.selectedRate,
    required this.onRateChanged,
  });

  static const _rates = [1, 2, 5, 10];

  @override
  Widget build(BuildContext context) {
    final totalPerSecond = selectedRate * 10;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            'TICKS / STOCK',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: _rates.map((rate) {
                final isSelected = rate == selectedRate;
                return GestureDetector(
                  onTap: () => onRateChanged(rate),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.surfaceHighlight
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '$rate/s',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: isSelected
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const Spacer(),
          Text(
            '$totalPerSecond/s total',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
