import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:flutter/material.dart';

/// Binance-style 24h Low-to-High range bar showing where the current spot
/// price sits within today's trading band.
class PriceRangeBar extends StatelessWidget {
  const PriceRangeBar({
    super.key,
    required this.low24h,
    required this.high24h,
    required this.currentPrice,
  });

  final double low24h;
  final double high24h;
  final double currentPrice;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final span = high24h - low24h;
    final ratio = span > 0
        ? ((currentPrice - low24h) / span).clamp(0.0, 1.0)
        : 0.5;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.range24hSection, style: textTheme.titleMedium),
                Text(
                  '${(ratio * 100).toStringAsFixed(0)}% of range',
                  style: textTheme.labelSmall,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final markerX = (width - 12) * ratio;
                return SizedBox(
                  height: 16,
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusFull),
                          gradient: LinearGradient(
                            colors: [
                              AppColors.bearish,
                              colorScheme.primary,
                              AppColors.bullish,
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        left: markerX,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.primary,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: AppSizes.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'L: ${AppFormatters.formatPrice(low24h)}',
                  style: textTheme.bodySmall,
                ),
                Text(
                  'H: ${AppFormatters.formatPrice(high24h)}',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
