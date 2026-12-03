import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../market/presentation/widgets/market_row.dart';

class WatchlistRow extends StatefulWidget {
  final String symbol;
  final int currentPrice;
  final int openPrice;
  final int? previousPrice;
  final VoidCallback? onTap;

  const WatchlistRow({
    super.key,
    required this.symbol,
    required this.currentPrice,
    required this.openPrice,
    this.previousPrice,
    this.onTap,
  });

  @override
  State<WatchlistRow> createState() => _WatchlistRowState();
}

class _WatchlistRowState extends State<WatchlistRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flashController;
  late Animation<Color?> _flashAnimation;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );
    _flashAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_flashController);
  }

  @override
  void didUpdateWidget(WatchlistRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentPrice != oldWidget.currentPrice &&
        oldWidget.previousPrice != null) {
      Color flashColor;
      if (widget.currentPrice > oldWidget.currentPrice) {
        flashColor = AppColors.greenFlash;
      } else if (widget.currentPrice < oldWidget.currentPrice) {
        flashColor = AppColors.redFlash;
      } else {
        return;
      }
      _flashAnimation = ColorTween(
        begin: flashColor,
        end: Colors.transparent,
      ).animate(_flashController);
      _flashController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final change = widget.currentPrice - widget.openPrice;
    final changePct = widget.openPrice != 0
        ? (change / widget.openPrice) * 100
        : 0.0;
    final isPositive = change >= 0;
    final changeColor = isPositive ? AppColors.green : AppColors.red;

    final displayChange = isPositive
        ? '+${formatPrice(change)}'
        : '−${formatPrice(change.abs())}';
    final displayPct = isPositive
        ? '+${changePct.toStringAsFixed(2)}%'
        : '−${changePct.abs().toStringAsFixed(2)}%';

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        height: 64,
        padding: const EdgeInsets.only(left: 12, right: 16),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: Row(
          children: [
            // Drag handle (visual only — ReorderableListView provides actual dragging)
            Icon(Icons.drag_indicator, size: 16, color: AppColors.textTertiary),
            const SizedBox(width: 10),
            // Symbol
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.symbol,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'NSE',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            // Right side: LTP + change
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _flashAnimation,
                  builder: (context, child) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: _flashAnimation.value ?? Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: child,
                    );
                  },
                  child: Text(
                    formatPrice(widget.currentPrice),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    '$displayChange  $displayPct',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: changeColor,
                    ),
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
