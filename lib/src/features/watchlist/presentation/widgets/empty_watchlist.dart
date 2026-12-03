import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class EmptyWatchlist extends StatelessWidget {
  final String watchlistName;
  final VoidCallback onAddStocks;

  const EmptyWatchlist({
    super.key,
    required this.watchlistName,
    required this.onAddStocks,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.star_outline_rounded,
                size: 32,
                color: AppColors.blue,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$watchlistName is empty',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add any of the 10 NSE stocks to start tracking live prices here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onAddStocks,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  foregroundColor: AppColors.textPrimary,
                ),
                child: const Text('+ Add stocks'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
