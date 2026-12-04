import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/presentation/widgets/coin_avatar.dart';
import 'package:crypto_currency/presentation/widgets/price_change_badge.dart';
import 'package:crypto_currency/presentation/widgets/sparkline_chart.dart';
import 'package:flutter/material.dart';

/// Reusable coin row card shared across Markets, Market Stats, and Watchlist.
class CoinListTile extends StatelessWidget {
  const CoinListTile({
    super.key,
    required this.coin,
    required this.isWatchlisted,
    required this.onTap,
    required this.onWatchlistTap,
    this.showSparkline = true,
    this.heroTagPrefix = 'market',
  });

  final CoinEntity coin;
  final bool isWatchlisted;
  final VoidCallback onTap;
  final VoidCallback onWatchlistTap;
  final bool showSparkline;
  final String heroTagPrefix;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.sm,
            vertical: AppSizes.sm,
          ),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: Text(
                  '${coin.marketCapRank}',
                  style: textTheme.labelSmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: AppSizes.xxs + 2),
              Hero(
                tag: '${heroTagPrefix}_coin_avatar_${coin.id}',
                child: CoinAvatar(
                  imageUrl: coin.image,
                  symbol: coin.symbol,
                  size: 34,
                ),
              ),
              const SizedBox(width: AppSizes.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: coin.symbol.toUpperCase(),
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: AppSizes.fontMd,
                          fontWeight: FontWeight.w700,
                        ),
                        children: [
                          TextSpan(
                            text: '/USDT',
                            style: textTheme.labelSmall?.copyWith(fontSize: 10),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${coin.name} • ${AppFormatters.formatCompactCurrency(coin.marketCap)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (showSparkline && coin.sparklineIn7d.length >= 2) ...[
                const SizedBox(width: AppSizes.xs),
                SparklineChart(
                  prices: coin.sparklineIn7d,
                  isPositive: coin.isPositive24h,
                  width: 48,
                  height: 24,
                ),
              ],
              const SizedBox(width: AppSizes.xs),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppFormatters.formatPrice(coin.currentPrice),
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: AppSizes.fontMd,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSizes.xxs),
                  PriceChangeBadge(
                    percentage: coin.priceChangePercentage24h,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(width: AppSizes.xxs),
              IconButton(
                onPressed: onWatchlistTap,
                tooltip: isWatchlisted
                    ? 'Remove from watchlist'
                    : 'Add to watchlist',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 32,
                  height: 32,
                ),
                iconSize: 20,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) =>
                      ScaleTransition(scale: anim, child: child),
                  child: Icon(
                    isWatchlisted
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    key: ValueKey(isWatchlisted),
                    color: isWatchlisted
                        ? AppColors.watchlistStar
                        : textTheme.bodySmall?.color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
