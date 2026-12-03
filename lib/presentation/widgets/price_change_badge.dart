import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:flutter/material.dart';

/// Semantic bullish/bearish percentage badge used across all screens.
class PriceChangeBadge extends StatelessWidget {
  const PriceChangeBadge({
    super.key,
    required this.percentage,
    this.compact = false,
  });

  final double percentage;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final isPositive = percentage >= 0;
    final foreground = isPositive ? AppColors.bullish : AppColors.bearish;
    final background =
        isPositive ? AppColors.bullishSurface : AppColors.bearishSurface;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSizes.xs : AppSizes.sm,
        vertical: compact ? AppSizes.xxs : AppSizes.xxs + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPositive
                ? Icons.arrow_drop_up_rounded
                : Icons.arrow_drop_down_rounded,
            size: compact ? 16 : 18,
            color: foreground,
          ),
          Text(
            AppFormatters.formatPercentage(percentage.abs(), includeSign: false),
            style: TextStyle(
              color: foreground,
              fontSize: compact ? AppSizes.fontXs : AppSizes.fontSm,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
