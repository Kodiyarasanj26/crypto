import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:flutter/material.dart';

/// Displays circulating, total, and max supply along with a visual ratio bar.
class SupplyProgressBar extends StatelessWidget {
  const SupplyProgressBar({
    super.key,
    required this.symbol,
    required this.circulatingSupply,
    required this.totalSupply,
    required this.maxSupply,
    required this.progress,
  });

  final String symbol;
  final double circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppStrings.circulatingSupply, style: textTheme.bodySmall),
                Text(
                  AppFormatters.formatSupply(circulatingSupply, symbol: symbol),
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: AppSizes.fontMd,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              child: LinearProgressIndicator(
                value: progress ?? 1.0,
                minHeight: AppSizes.supplyBarHeight,
                backgroundColor: colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress != null ? AppColors.primary : AppColors.secondary,
                ),
              ),
            ),
            if (progress != null) ...[
              const SizedBox(height: AppSizes.xxs),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${(progress! * 100).toStringAsFixed(1)}% in circulation',
                  style: textTheme.labelSmall,
                ),
              ),
            ],
            const Divider(height: AppSizes.lg),
            _SupplyRow(
              label: AppStrings.totalSupply,
              value: AppFormatters.formatSupply(totalSupply, symbol: symbol),
            ),
            const SizedBox(height: AppSizes.xs),
            _SupplyRow(
              label: AppStrings.maxSupply,
              value: maxSupply == null
                  ? AppStrings.unlimited
                  : AppFormatters.formatSupply(maxSupply, symbol: symbol),
            ),
          ],
        ),
      ),
    );
  }
}

class _SupplyRow extends StatelessWidget {
  const _SupplyRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textTheme.bodySmall),
        Text(
          value,
          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
