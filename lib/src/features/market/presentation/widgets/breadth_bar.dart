import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class BreadthBar extends StatelessWidget {
  final int advancing;
  final int declining;

  const BreadthBar({
    super.key,
    required this.advancing,
    required this.declining,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '▲ $advancing advancing',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.green,
                ),
              ),
              Text(
                '$declining declining ▼',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Row(
              children: [
                if (advancing > 0)
                  Expanded(
                    flex: advancing,
                    child: Container(height: 4, color: AppColors.green),
                  ),
                if (advancing > 0 && declining > 0) const SizedBox(width: 3),
                if (declining > 0)
                  Expanded(
                    flex: declining,
                    child: Container(height: 4, color: AppColors.red),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
