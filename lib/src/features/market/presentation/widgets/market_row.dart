import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

String formatPrice(int paise) {
  final rupees = paise / 100;
  final parts = rupees.toStringAsFixed(2).split('.');
  final intPart = parts[0];
  final decPart = parts[1];

  // Indian grouping: last 3 digits, then groups of 2
  final isNegative = intPart.startsWith('-');
  final digits = isNegative ? intPart.substring(1) : intPart;

  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final last3 = digits.substring(digits.length - 3);
    final remaining = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (var i = remaining.length; i > 0; i -= 2) {
      final start = i - 2 < 0 ? 0 : i - 2;
      if (buffer.isNotEmpty) buffer.write(',');
      buffer.write(remaining.substring(start, i));
    }
    // Reverse the groups since we built them backwards
    final groups = buffer.toString().split(',').reversed.join(',');
    grouped = '$groups,$last3';
  }

  final prefix = isNegative ? '-' : '';
  return '$prefix$grouped.$decPart';
}

class MarketRow extends StatefulWidget {
  final String symbol;
  final int currentPrice;
  final int openPrice;
  final int? previousPrice;

  const MarketRow({
    super.key,
    required this.symbol,
    required this.currentPrice,
    required this.openPrice,
    this.previousPrice,
  });

  @override
  State<MarketRow> createState() => _MarketRowState();
}

class _MarketRowState extends State<MarketRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flashController;
  late Animation<Color?> _flashAnimation;
  Color _flashColor = Colors.transparent;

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
  void didUpdateWidget(MarketRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentPrice != oldWidget.currentPrice &&
        oldWidget.previousPrice != null) {
      if (widget.currentPrice > oldWidget.currentPrice) {
        _flashColor = AppColors.greenFlash;
      } else if (widget.currentPrice < oldWidget.currentPrice) {
        _flashColor = AppColors.redFlash;
      } else {
        return;
      }
      _flashAnimation = ColorTween(
        begin: _flashColor,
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

    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      child: Row(
        children: [
          // Symbol column
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  widget.symbol,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 1),
                Text(
                  'NSE',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          // LTP column with flash
          SizedBox(
            width: 98,
            child: Align(
              alignment: Alignment.centerRight,
              child: AnimatedBuilder(
                animation: _flashAnimation,
                builder: (context, child) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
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
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ),
          ),
          // Change column
          SizedBox(
            width: 62,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                displayChange,

                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: changeColor,
                ),
              ),
            ),
          ),
          // Change % column
          SizedBox(
            width: 62,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                displayPct,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: changeColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
