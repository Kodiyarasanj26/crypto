import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Interactive price chart supporting timeframe tabs and touch-scrubbing.
class InteractivePriceChart extends StatelessWidget {
  const InteractivePriceChart({
    super.key,
    required this.points,
    required this.selectedTimeframe,
    required this.onTimeframeSelected,
    this.isLoading = false,
    this.onPointScrubbed,
  });

  final List<ChartPointEntity> points;
  final ChartTimeframe selectedTimeframe;
  final ValueChanged<ChartTimeframe> onTimeframeSelected;
  final bool isLoading;
  final ValueChanged<ChartPointEntity?>? onPointScrubbed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isBullish = points.length >= 2
        ? points.last.price >= points.first.price
        : true;
    final lineColor = isBullish ? AppColors.bullish : AppColors.bearish;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: AppSizes.chartHeight,
          child: Stack(
            children: [
              if (points.length >= 2)
                _buildLineChart(context, lineColor)
              else
                Center(
                  child: Text(
                    'Chart data unavailable',
                    style: textTheme.bodyMedium,
                  ),
                ),
              if (isLoading)
                Positioned.fill(
                  child: Container(
                    color: colorScheme.surface.withValues(alpha: 0.55),
                    child: const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: ChartTimeframe.values.map((tf) {
            final isSelected = tf == selectedTimeframe;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: InkWell(
                  onTap: () => onTimeframeSelected(tf),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : colorScheme.outline,
                      ),
                    ),
                    child: Text(
                      tf.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: AppSizes.fontSm,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? Colors.white
                            : textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(growable: false),
        ),
      ],
    );
  }

  Widget _buildLineChart(BuildContext context, Color lineColor) {
    final spots = <FlSpot>[];
    var minY = points.first.price;
    var maxY = points.first.price;

    for (var i = 0; i < points.length; i++) {
      final y = points[i].price;
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
      spots.add(FlSpot(i.toDouble(), y));
    }

    final range = (maxY - minY) == 0 ? (maxY * 0.05) : (maxY - minY);
    final padding = range * 0.12;
    final textTheme = Theme.of(context).textTheme;
    final outlineColor = Theme.of(context).colorScheme.outline;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (points.length - 1).toDouble(),
        minY: (minY - padding).clamp(0.0, double.infinity),
        maxY: maxY + padding,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: range / 3,
          getDrawingHorizontalLine: (_) => FlLine(
            color: outlineColor.withValues(alpha: 0.35),
            strokeWidth: 1,
            dashArray: const [4, 4],
          ),
        ),
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchCallback: (event, response) {
            if (onPointScrubbed == null) return;
            if (!event.isInterestedForInteractions ||
                response?.lineBarSpots == null ||
                response!.lineBarSpots!.isEmpty) {
              onPointScrubbed!(null);
              return;
            }
            final idx = response.lineBarSpots!.first.spotIndex;
            if (idx >= 0 && idx < points.length) {
              onPointScrubbed!(points[idx]);
            }
          },
          getTouchedSpotIndicator: (_, spotIndexes) {
            return spotIndexes.map((_) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: lineColor.withValues(alpha: 0.7),
                  strokeWidth: 1.5,
                  dashArray: const [4, 4],
                ),
                FlDotData(
                  show: true,
                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                    radius: 5,
                    color: lineColor,
                    strokeWidth: 2,
                    strokeColor: Colors.white,
                  ),
                ),
              );
            }).toList(growable: false);
          },
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) =>
                Theme.of(context).colorScheme.surfaceContainerHighest,
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.spotIndex;
                final point = points[idx];
                return LineTooltipItem(
                  '${AppFormatters.formatPrice(point.price)}\n',
                  textTheme.titleMedium!.copyWith(
                    fontSize: AppSizes.fontMd,
                    fontWeight: FontWeight.w700,
                  ),
                  children: [
                    TextSpan(
                      text: AppFormatters.formatChartDate(
                        point.timestampMs,
                        days: selectedTimeframe.days,
                      ),
                      style: textTheme.bodySmall,
                    ),
                  ],
                );
              }).toList(growable: false);
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.22,
            color: lineColor,
            barWidth: 2.4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.28),
                  lineColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
