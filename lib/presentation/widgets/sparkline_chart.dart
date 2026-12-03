import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:flutter/material.dart';

/// Lightweight 7-day trend sparkline painted directly on Canvas for 60fps lists.
class SparklineChart extends StatelessWidget {
  const SparklineChart({
    super.key,
    required this.prices,
    required this.isPositive,
    this.width = AppSizes.sparklineWidth,
    this.height = AppSizes.sparklineHeight,
  });

  final List<double> prices;
  final bool isPositive;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (prices.length < 2) {
      return SizedBox(width: width, height: height);
    }

    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _SparklinePainter(
          prices: prices,
          color: isPositive ? AppColors.bullish : AppColors.bearish,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter({
    required this.prices,
    required this.color,
  });

  final List<double> prices;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final minVal = prices.reduce((a, b) => a < b ? a : b);
    final maxVal = prices.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    for (int i = 0; i < prices.length; i++) {
      final x = (i / (prices.length - 1)) * size.width;
      final normalizedY = (prices[i] - minVal) / range;
      final y = size.height - (normalizedY * (size.height - 4)) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final strokePaint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.prices != prices || oldDelegate.color != color;
  }
}
