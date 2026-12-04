import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/entities/market_stats_entity.dart';
import 'package:crypto_currency/presentation/blocs/market_stats/market_stats_bloc.dart';
import 'package:crypto_currency/presentation/blocs/market_stats/market_stats_event.dart';
import 'package:crypto_currency/presentation/blocs/market_stats/market_stats_state.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_event.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_state.dart';
import 'package:crypto_currency/presentation/screens/coin_detail_screen.dart';
import 'package:crypto_currency/presentation/widgets/app_state_views.dart';
import 'package:crypto_currency/presentation/widgets/coin_list_tile.dart';
import 'package:crypto_currency/presentation/widgets/metric_stat_card.dart';
import 'package:crypto_currency/presentation/widgets/price_change_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Market Statistics screen displaying global crypto KPIs, BTC/ETH dominance,
/// and 24h Top Gainers & Losers.
class MarketStatsScreen extends StatelessWidget {
  const MarketStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketStatsBloc, MarketStatsState>(
      builder: (context, state) {
        return switch (state.status) {
          MarketStatsStatus.initial ||
          MarketStatsStatus.loading =>
            const AppLoadingList(itemCount: 6),
          MarketStatsStatus.failure => AppErrorView(
              message: state.errorMessage ?? AppStrings.errorTitle,
              onRetry: () => context
                  .read<MarketStatsBloc>()
                  .add(const MarketStatsRequested()),
            ),
          MarketStatsStatus.loaded => _StatsContent(stats: state.stats!),
        };
      },
    );
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.stats});

  final MarketStatsEntity stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<MarketStatsBloc>().add(const MarketStatsRequested());
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSizes.sm,
            crossAxisSpacing: AppSizes.sm,
            childAspectRatio: 1.75,
            children: [
              MetricStatCard(
                label: AppStrings.globalMarketCap,
                value:
                    AppFormatters.formatCompactCurrency(stats.totalMarketCapUsd),
                trailing: PriceChangeBadge(
                  percentage: stats.marketCapChangePercentage24hUsd,
                  compact: true,
                ),
              ),
              MetricStatCard(
                label: AppStrings.globalVolume24h,
                value:
                    AppFormatters.formatCompactCurrency(stats.totalVolume24hUsd),
                icon: Icons.show_chart_rounded,
              ),
              MetricStatCard(
                label: AppStrings.activeCoins,
                value: AppFormatters.formatCount(stats.activeCryptocurrencies),
                icon: Icons.toll_rounded,
              ),
              MetricStatCard(
                label: AppStrings.activeMarkets,
                value: AppFormatters.formatCount(stats.markets),
                icon: Icons.storefront_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          _DominanceCard(stats: stats),
          const SizedBox(height: AppSizes.lg),
          Text(AppStrings.topGainers, style: textTheme.titleLarge),
          const SizedBox(height: AppSizes.sm),
          _MoverList(coins: stats.topGainers, heroTagPrefix: 'gainer'),
          const SizedBox(height: AppSizes.lg),
          Text(AppStrings.topLosers, style: textTheme.titleLarge),
          const SizedBox(height: AppSizes.sm),
          _MoverList(coins: stats.topLosers, heroTagPrefix: 'loser'),
          const SizedBox(height: AppSizes.xl),
        ],
      ),
    );
  }
}

class _DominanceCard extends StatelessWidget {
  const _DominanceCard({required this.stats});

  final MarketStatsEntity stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final btcFlex = (stats.btcDominance * 10).round().clamp(1, 1000);
    final ethFlex = (stats.ethDominance * 10).round().clamp(1, 1000);
    final othersFlex = (stats.othersDominance * 10).round().clamp(1, 1000);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.dominanceTitle, style: textTheme.titleMedium),
            const SizedBox(height: AppSizes.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSizes.radiusFull),
              child: SizedBox(
                height: AppSizes.dominanceBarHeight,
                child: Row(
                  children: [
                    Expanded(
                      flex: btcFlex,
                      child: Container(color: AppColors.btcAccent),
                    ),
                    Expanded(
                      flex: ethFlex,
                      child: Container(color: AppColors.ethAccent),
                    ),
                    Expanded(
                      flex: othersFlex,
                      child: Container(color: AppColors.othersAccent),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _LegendItem(
                  color: AppColors.btcAccent,
                  label:
                      '${AppStrings.btcDominance} ${stats.btcDominance.toStringAsFixed(1)}%',
                ),
                _LegendItem(
                  color: AppColors.ethAccent,
                  label:
                      '${AppStrings.ethDominance} ${stats.ethDominance.toStringAsFixed(1)}%',
                ),
                _LegendItem(
                  color: AppColors.othersAccent,
                  label:
                      '${AppStrings.othersDominance} ${stats.othersDominance.toStringAsFixed(1)}%',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _MoverList extends StatelessWidget {
  const _MoverList({
    required this.coins,
    required this.heroTagPrefix,
  });

  final List<CoinEntity> coins;
  final String heroTagPrefix;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, watchState) {
        return Column(
          children: coins.map((coin) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.xs),
              child: CoinListTile(
                coin: coin,
                isWatchlisted: watchState.isSaved(coin.id),
                showSparkline: false,
                heroTagPrefix: heroTagPrefix,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => CoinDetailScreen(
                        coinId: coin.id,
                        initialCoin: coin,
                        heroTagPrefix: heroTagPrefix,
                      ),
                    ),
                  );
                },
                onWatchlistTap: () => context
                    .read<WatchlistBloc>()
                    .add(WatchlistToggled(coin.id)),
              ),
            );
          }).toList(growable: false),
        );
      },
    );
  }
}
