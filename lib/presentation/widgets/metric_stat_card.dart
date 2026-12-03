import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:flutter/material.dart';

/// Reusable KPI metric tile used on Coin Details and Market Statistics screens.
class MetricStatCard extends StatelessWidget {
  const MetricStatCard({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
    this.icon,
  });

  final String label;
  final String value;
  final Widget? trailing;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 15, color: textTheme.bodySmall?.color),
                  const SizedBox(width: AppSizes.xxs),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.xs),
            Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: AppSizes.xs),
                  trailing!,
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
