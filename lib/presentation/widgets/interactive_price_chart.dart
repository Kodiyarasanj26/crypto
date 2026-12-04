import 'dart:math' as math;

import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

enum ChartDisplayMode { area, candles }

/// Pro trading chart supporting Area+MA (Binomo style) and OHLC Candles
/// (Binance style), timeframe tabs, high/low markers, and touch scrubbing.
class InteractivePriceChart extends StatefulWidget {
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
  State<InteractivePriceChart> createState() => _InteractivePriceChartState();
}

class _InteractivePriceChartState extends State<InteractivePriceChart> {
  ChartDisplayMode _mode = ChartDisplayMode.area;
  int? _scrubbedCandleIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final points = widget.points;

    final hasData = points.length >= 2;
    final periodMin =
        hasData ? points.map((p) => p.price).reduce(math.min) : 0.0;
    final periodMax =
        hasData ? points.map((p) => p.price).reduce(math.max) : 0.0;
    final periodChangePct = hasData && points.first.price > 0
        ? ((points.last.price - points.first.price) / points.first.price) * 100
        : 0.0;
    final isBullish = periodChangePct >= 0;
    final lineColor = isBullish ? AppColors.bullish : AppColors.bearish;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChartHeaderRow(
          mode: _mode,
          hasData: hasData,
          periodMin: periodMin,
          periodMax: periodMax,
          periodChangePct: periodChangePct,
          timeframeLabel: widget.selectedTimeframe.label,
          onModeChanged: (next) {
            setState(() {
              _mode = next;
              _scrubbedCandleIndex = null;
            });
            widget.onPointScrubbed?.call(null);
          },
        ),
        const SizedBox(height: AppSizes.sm),
        SizedBox(
          height: AppSizes.chartHeight,
          child: Stack(
            children: [
              if (hasData)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 240),
                  child: _mode == ChartDisplayMode.area
                      ? _buildAreaChart(
                          context,
                          key: ValueKey('area_${widget.selectedTimeframe.days}'),
                          lineColor: lineColor,
                          minY: periodMin,
                          maxY: periodMax,
                        )
                      : _CandlestickChartView(
                          key: ValueKey(
                            'candles_${widget.selectedTimeframe.days}',
                          ),
                          points: points,
                          timeframeDays: widget.selectedTimeframe.days,
                          scrubbedIndex: _scrubbedCandleIndex,
                          onScrub: (index, point) {
                            if (_scrubbedCandleIndex != index) {
                              setState(() => _scrubbedCandleIndex = index);
                            }
                            widget.onPointScrubbed?.call(point);
                          },
                        ),
                )
              else
                Center(
                  child: Text(
                    'Chart data unavailable',
                    style: textTheme.bodyMedium,
                  ),
                ),
              if (widget.isLoading)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surface.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: const Center(
                      child: CircularProgressIndicator.adaptive(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.md),
        _TimeframeBar(
          selectedTimeframe: widget.selectedTimeframe,
          onSelected: widget.onTimeframeSelected,
        ),
      ],
    );
  }

  Widget _buildAreaChart(
    BuildContext context, {
    required Key key,
    required Color lineColor,
    required double minY,
    required double maxY,
  }) {
    final points = widget.points;
    final spots = <FlSpot>[];
    final maSpots = <FlSpot>[];
    const maWindow = 6;

    for (var i = 0; i < points.length; i++) {
      spots.add(FlSpot(i.toDouble(), points[i].price));
      final start = math.max(0, i - maWindow + 1);
      var sum = 0.0;
      for (var j = start; j <= i; j++) {
        sum += points[j].price;
      }
      maSpots.add(FlSpot(i.toDouble(), sum / (i - start + 1)));
    }

    final range = (maxY - minY) == 0 ? (maxY * 0.05) : (maxY - minY);
    final padding = range * 0.14;
    final chartMinY = (minY - padding).clamp(0.0, double.infinity);
    final chartMaxY = maxY + padding;
    final textTheme = Theme.of(context).textTheme;
    final outlineColor = Theme.of(context).colorScheme.outline;
    final lastPrice = points.last.price;

    return LineChart(
      key: key,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      LineChartData(
        minX: 0,
        maxX: (points.length - 1).toDouble(),
        minY: chartMinY,
        maxY: chartMaxY,
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: lastPrice,
              color: lineColor.withValues(alpha: 0.45),
              strokeWidth: 1,
              dashArray: const [5, 4],
            ),
          ],
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: range / 3,
          verticalInterval: math.max(1, (points.length / 4).floorToDouble()),
          getDrawingHorizontalLine: (_) => FlLine(
            color: outlineColor.withValues(alpha: 0.28),
            strokeWidth: 0.8,
            dashArray: const [4, 4],
          ),
          getDrawingVerticalLine: (_) => FlLine(
            color: outlineColor.withValues(alpha: 0.16),
            strokeWidth: 0.8,
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 58,
              interval: range / 2,
              getTitlesWidget: (value, meta) {
                if (value <= chartMinY || value >= chartMaxY) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: Text(
                    _compactAxisPrice(value),
                    style: textTheme.labelSmall?.copyWith(fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          enabled: true,
          handleBuiltInTouches: true,
          touchCallback: (event, response) {
            if (widget.onPointScrubbed == null) return;
            if (!event.isInterestedForInteractions ||
                response?.lineBarSpots == null ||
                response!.lineBarSpots!.isEmpty) {
              widget.onPointScrubbed!(null);
              return;
            }
            final idx = response.lineBarSpots!.first.spotIndex;
            if (idx >= 0 && idx < points.length) {
              widget.onPointScrubbed!(points[idx]);
            }
          },
          getTouchedSpotIndicator: (_, spotIndexes) {
            return spotIndexes.map((barIdx) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: lineColor.withValues(alpha: 0.8),
                  strokeWidth: 1.2,
                  dashArray: const [4, 4],
                ),
                FlDotData(
                  show: barIdx == 0,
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
                if (spot.barIndex != 0) return null;
                final point = points[spot.spotIndex];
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
                        days: widget.selectedTimeframe.days,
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
            barWidth: 2.3,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              checkToShowDot: (spot, _) => spot.x == spots.last.x,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 4.5,
                color: lineColor,
                strokeWidth: 3,
                strokeColor: lineColor.withValues(alpha: 0.3),
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.30),
                  lineColor.withValues(alpha: 0.04),
                  lineColor.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
          LineChartBarData(
            spots: maSpots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.movingAverage.withValues(alpha: 0.72),
            barWidth: 1.2,
            dashArray: const [4, 3],
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  String _compactAxisPrice(double value) {
    if (value >= 1000) return '\$${(value / 1000).toStringAsFixed(1)}K';
    if (value >= 1) return '\$${value.toStringAsFixed(2)}';
    return '\$${value.toStringAsFixed(4)}';
  }
}

class _ChartHeaderRow extends StatelessWidget {
  const _ChartHeaderRow({
    required this.mode,
    required this.hasData,
    required this.periodMin,
    required this.periodMax,
    required this.periodChangePct,
    required this.timeframeLabel,
    required this.onModeChanged,
  });

  final ChartDisplayMode mode;
  final bool hasData;
  final double periodMin;
  final double periodMax;
  final double periodChangePct;
  final String timeframeLabel;
  final ValueChanged<ChartDisplayMode> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isBullish = periodChangePct >= 0;

    return Row(
      children: [
        if (hasData)
          Expanded(
            child: Wrap(
              spacing: AppSizes.xs,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '$timeframeLabel ${AppFormatters.formatPercentage(periodChangePct)}',
                  style: textTheme.labelSmall?.copyWith(
                    color: isBullish ? AppColors.bullish : AppColors.bearish,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'H ${AppFormatters.formatPrice(periodMax)}',
                  style: textTheme.labelSmall,
                ),
                Text(
                  'L ${AppFormatters.formatPrice(periodMin)}',
                  style: textTheme.labelSmall,
                ),
              ],
            ),
          )
        else
          const Spacer(),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(color: colorScheme.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModeChip(
                label: AppStrings.chartLineMode,
                icon: Icons.show_chart_rounded,
                selected: mode == ChartDisplayMode.area,
                onTap: () => onModeChanged(ChartDisplayMode.area),
              ),
              _ModeChip(
                label: AppStrings.chartCandleMode,
                icon: Icons.candlestick_chart_rounded,
                selected: mode == ChartDisplayMode.candles,
                onTap: () => onModeChanged(ChartDisplayMode.candles),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusSm - 2),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm - 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: AppSizes.fontXs,
                fontWeight: FontWeight.w700,
                color: selected ? colorScheme.onPrimary : colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeframeBar extends StatelessWidget {
  const _TimeframeBar({
    required this.selectedTimeframe,
    required this.onSelected,
  });

  final ChartTimeframe selectedTimeframe;
  final ValueChanged<ChartTimeframe> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: ChartTimeframe.values.map((tf) {
        final isSelected = tf == selectedTimeframe;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: InkWell(
              onTap: () => onSelected(tf),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
                decoration: BoxDecoration(
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  border: Border.all(
                    color: isSelected
                        ? colorScheme.primary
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
                        ? colorScheme.onPrimary
                        : textTheme.bodyMedium?.color,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(growable: false),
    );
  }
}

class _OhlcCandle {
  const _OhlcCandle({
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    required this.timestampMs,
  });

  final double open;
  final double high;
  final double low;
  final double close;
  final int timestampMs;

  bool get isBullish => close >= open;
}

class _CandlestickChartView extends StatelessWidget {
  const _CandlestickChartView({
    super.key,
    required this.points,
    required this.timeframeDays,
    required this.scrubbedIndex,
    required this.onScrub,
  });

  final List<ChartPointEntity> points;
  final int timeframeDays;
  final int? scrubbedIndex;
  final void Function(int? index, ChartPointEntity? point) onScrub;

  List<_OhlcCandle> _buildCandles() {
    const targetBuckets = 26;
    final bucketSize = math.max(1, (points.length / targetBuckets).ceil());
    final candles = <_OhlcCandle>[];

    for (var i = 0; i < points.length; i += bucketSize) {
      final slice = points.sublist(i, math.min(points.length, i + bucketSize));
      final open = candles.isNotEmpty ? candles.last.close : slice.first.price;
      final close = slice.last.price;
      var high = math.max(open, close);
      var low = math.min(open, close);
      for (final p in slice) {
        if (p.price > high) high = p.price;
        if (p.price < low) low = p.price;
      }
      candles.add(
        _OhlcCandle(
          open: open,
          high: high,
          low: low,
          close: close,
          timestampMs: slice.last.timestampMs,
        ),
      );
    }
    return candles;
  }

  @override
  Widget build(BuildContext context) {
    final candles = _buildCandles();
    if (candles.isEmpty) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final active = scrubbedIndex != null &&
            scrubbedIndex! >= 0 &&
            scrubbedIndex! < candles.length
        ? candles[scrubbedIndex!]
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        void handleTouch(Offset localPos) {
          final chartWidth = constraints.maxWidth - 52;
          if (chartWidth <= 0) return;
          final idx = ((localPos.dx / chartWidth) * candles.length)
              .floor()
              .clamp(0, candles.length - 1);
          final candle = candles[idx];
          onScrub(
            idx,
            ChartPointEntity(
              timestampMs: candle.timestampMs,
              price: candle.close,
            ),
          );
        }

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragDown: (d) => handleTouch(d.localPosition),
          onHorizontalDragUpdate: (d) => handleTouch(d.localPosition),
          onHorizontalDragEnd: (_) => onScrub(null, null),
          onTapUp: (_) => onScrub(null, null),
          child: Stack(
            children: [
              CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: _CandlePainter(
                  candles: candles,
                  scrubbedIndex: scrubbedIndex,
                  gridColor: colorScheme.outline.withValues(alpha: 0.25),
                  labelColor: textTheme.labelSmall?.color ?? Colors.grey,
                ),
              ),
              if (active != null)
                Positioned(
                  top: 4,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(color: colorScheme.outline),
                    ),
                    child: Text(
                      'O ${AppFormatters.formatPrice(active.open)}  '
                      'H ${AppFormatters.formatPrice(active.high)}  '
                      'L ${AppFormatters.formatPrice(active.low)}  '
                      'C ${AppFormatters.formatPrice(active.close)}',
                      style: textTheme.labelSmall?.copyWith(fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CandlePainter extends CustomPainter {
  _CandlePainter({
    required this.candles,
    required this.scrubbedIndex,
    required this.gridColor,
    required this.labelColor,
  });

  final List<_OhlcCandle> candles;
  final int? scrubbedIndex;
  final Color gridColor;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    const axisWidth = 52.0;
    final chartWidth = size.width - axisWidth;
    final chartHeight = size.height;

    var minY = candles.first.low;
    var maxY = candles.first.high;
    for (final c in candles) {
      if (c.low < minY) minY = c.low;
      if (c.high > maxY) maxY = c.high;
    }
    final range = (maxY - minY) == 0 ? (maxY * 0.05) : (maxY - minY);
    final paddedMin = minY - range * 0.1;
    final paddedMax = maxY + range * 0.1;
    final paddedRange = paddedMax - paddedMin;

    double yFor(double price) {
      final norm = (price - paddedMin) / paddedRange;
      return chartHeight - (norm * (chartHeight - 16)) - 8;
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.8;

    for (var i = 1; i <= 3; i++) {
      final y = chartHeight * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(chartWidth, y), gridPaint);
      final price = paddedMax - (paddedRange * (y / chartHeight));
      final tp = TextPainter(
        text: TextSpan(
          text: price >= 1000
              ? '\$${(price / 1000).toStringAsFixed(1)}K'
              : AppFormatters.formatPrice(price),
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(chartWidth + 6, y - tp.height / 2));
    }

    final step = chartWidth / candles.length;
    final bodyWidth = math.max(3.0, step * 0.56);

    for (var i = 0; i < candles.length; i++) {
      final c = candles[i];
      final centerX = (i + 0.5) * step;
      final color = c.isBullish ? AppColors.bullish : AppColors.bearish;

      final wickPaint = Paint()
        ..color = color
        ..strokeWidth = 1.3;
      canvas.drawLine(
        Offset(centerX, yFor(c.high)),
        Offset(centerX, yFor(c.low)),
        wickPaint,
      );

      final top = yFor(math.max(c.open, c.close));
      final bottom = yFor(math.min(c.open, c.close));
      final rect = Rect.fromLTRB(
        centerX - bodyWidth / 2,
        top,
        centerX + bodyWidth / 2,
        math.max(bottom, top + 2.0),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        Paint()..color = color,
      );

      if (scrubbedIndex == i) {
        canvas.drawLine(
          Offset(centerX, 0),
          Offset(centerX, chartHeight),
          Paint()
            ..color = labelColor.withValues(alpha: 0.65)
            ..strokeWidth = 1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CandlePainter oldDelegate) {
    return oldDelegate.candles != candles ||
        oldDelegate.scrubbedIndex != scrubbedIndex;
  }
}
