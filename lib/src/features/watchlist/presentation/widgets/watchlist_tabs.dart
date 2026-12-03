import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/models/watchlist.dart';

class WatchlistTabs extends StatelessWidget {
  final List<Watchlist> watchlists;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onCreateNew;

  const WatchlistTabs({
    super.key,
    required this.watchlists,
    required this.selectedIndex,
    required this.onSelected,
    required this.onCreateNew,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: Row(
        children: [
          for (var i = 0; i < watchlists.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _buildTab(context, i),
          ],
          if (watchlists.isNotEmpty) const SizedBox(width: 8),
          _buildNewButton(context),
        ],
      ),
    );
  }

  Widget _buildTab(BuildContext context, int index) {
    final wl = watchlists[index];
    final isSelected = index == selectedIndex;

    return GestureDetector(
      onTap: () => onSelected(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.blueBadge : Colors.transparent,
          border: isSelected
              ? null
              : Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              wl.name,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? AppColors.blue : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${wl.symbols.length}',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppColors.blue : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewButton(BuildContext context) {
    return GestureDetector(
      onTap: onCreateNew,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border, style: BorderStyle.none),
          borderRadius: BorderRadius.circular(999),
        ),
        child: CustomPaint(
          painter: _DashedBorderPainter(color: AppColors.border, radius: 999),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(
              '+ New',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );

    // Draw dashed border by using path dash
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + 5).clamp(0, metric.length);
        canvas.drawPath(
          metric.extractPath(distance, end.toDouble()),
          paint,
        );
        distance += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
