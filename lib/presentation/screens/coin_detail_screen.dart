import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/di/injection_container.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/presentation/blocs/coin_detail/coin_detail_bloc.dart';
import 'package:crypto_currency/presentation/blocs/coin_detail/coin_detail_event.dart';
import 'package:crypto_currency/presentation/blocs/coin_detail/coin_detail_state.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_event.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_state.dart';
import 'package:crypto_currency/presentation/widgets/app_state_views.dart';
import 'package:crypto_currency/presentation/widgets/coin_avatar.dart';
import 'package:crypto_currency/presentation/widgets/interactive_price_chart.dart';
import 'package:crypto_currency/presentation/widgets/metric_stat_card.dart';
import 'package:crypto_currency/presentation/widgets/price_change_badge.dart';
import 'package:crypto_currency/presentation/widgets/supply_progress_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Coin Details view featuring interactive chart scrubbing, timeframe
/// selectors, key market metrics, supply progress, and watchlist toggle.
class CoinDetailScreen extends StatelessWidget {
  const CoinDetailScreen({
    super.key,
    required this.coinId,
    this.initialCoin,
  });

  final String coinId;
  final CoinEntity? initialCoin;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CoinDetailBloc>(
      create: (_) => sl<CoinDetailBloc>()..add(CoinDetailRequested(coinId)),
      child: _CoinDetailView(coinId: coinId, initialCoin: initialCoin),
    );
  }
}

class _CoinDetailView extends StatefulWidget {
  const _CoinDetailView({
    required this.coinId,
    required this.initialCoin,
  });

  final String coinId;
  final CoinEntity? initialCoin;

  @override
  State<_CoinDetailView> createState() => _CoinDetailViewState();
}

class _CoinDetailViewState extends State<_CoinDetailView> {
  ChartPointEntity? _scrubbedPoint;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<CoinDetailBloc, CoinDetailState>(
      builder: (context, state) {
        final displayCoin = state.coin ?? widget.initialCoin;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                if (displayCoin != null) ...[
                  CoinAvatar(
                    imageUrl: displayCoin.image,
                    symbol: displayCoin.symbol,
                    size: AppSizes.coinIconSm,
                  ),
                  const SizedBox(width: AppSizes.xs),
                ],
                Flexible(
                  child: Text(
                    displayCoin != null
                        ? '${displayCoin.name} (${displayCoin.symbol.toUpperCase()})'
                        : widget.coinId.toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              BlocBuilder<WatchlistBloc, WatchlistState>(
                builder: (context, watchState) {
                  final saved = watchState.isSaved(widget.coinId);
                  return IconButton(
                    onPressed: () {
                      context
                          .read<WatchlistBloc>()
                          .add(WatchlistToggled(widget.coinId));
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(
                              saved
                                  ? AppStrings.removedFromWatchlist
                                  : AppStrings.addedToWatchlist,
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                    },
                    icon: Icon(
                      saved ? Icons.star_rounded : Icons.star_border_rounded,
                      color: saved ? AppColors.watchlistStar : null,
                    ),
                  );
                },
              ),
            ],
          ),
          body: switch (state.status) {
            CoinDetailStatus.initial ||
            CoinDetailStatus.loading when displayCoin == null =>
              const AppLoadingList(itemCount: 5),
            CoinDetailStatus.failure when displayCoin == null => AppErrorView(
                message: state.errorMessage ?? AppStrings.errorTitle,
                onRetry: () => context
                    .read<CoinDetailBloc>()
                    .add(CoinDetailRequested(widget.coinId)),
              ),
            _ => _buildContent(context, state, displayCoin!, textTheme),
          },
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    CoinDetailState state,
    CoinEntity coin,
    TextTheme textTheme,
  ) {
    final activePrice = _scrubbedPoint?.price ?? coin.currentPrice;
    final detail = state.coin;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<CoinDetailBloc>().add(CoinDetailRequested(widget.coinId));
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSizes.md),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.xs,
                  vertical: AppSizes.xxs,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                ),
                child: Text(
                  'Rank #${coin.marketCapRank}',
                  style: textTheme.labelSmall,
                ),
              ),
              const SizedBox(width: AppSizes.xs),
              if (_scrubbedPoint != null)
                Text(
                  AppFormatters.formatChartDate(
                    _scrubbedPoint!.timestampMs,
                    days: state.timeframe.days,
                  ),
                  style: textTheme.bodySmall,
                ),
            ],
          ),
          const SizedBox(height: AppSizes.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  AppFormatters.formatPrice(activePrice),
                  style: textTheme.headlineLarge,
                ),
              ),
              PriceChangeBadge(percentage: coin.priceChangePercentage24h),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: state.status == CoinDetailStatus.loading &&
                      state.chartPoints.isEmpty
                  ? const SizedBox(
                      height: AppSizes.chartHeight + 48,
                      child: Center(
                        child: CircularProgressIndicator.adaptive(),
                      ),
                    )
                  : InteractivePriceChart(
                      points: state.chartPoints,
                      selectedTimeframe: state.timeframe,
                      isLoading: state.isChartLoading,
                      onTimeframeSelected: (tf) {
                        setState(() => _scrubbedPoint = null);
                        context
                            .read<CoinDetailBloc>()
                            .add(CoinChartTimeframeChanged(tf));
                      },
                      onPointScrubbed: (point) {
                        if (_scrubbedPoint != point) {
                          setState(() => _scrubbedPoint = point);
                        }
                      },
                    ),
            ),
          ),
          const SizedBox(height: AppSizes.lg),
          Text(AppStrings.marketStatsSection, style: textTheme.titleLarge),
          const SizedBox(height: AppSizes.sm),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSizes.sm,
            crossAxisSpacing: AppSizes.sm,
            childAspectRatio: 1.85,
            children: [
              MetricStatCard(
                label: AppStrings.marketCap,
                value: AppFormatters.formatCompactCurrency(coin.marketCap),
                icon: Icons.account_balance_wallet_outlined,
              ),
              MetricStatCard(
                label: AppStrings.volume24h,
                value: AppFormatters.formatCompactCurrency(coin.totalVolume),
                icon: Icons.bar_chart_rounded,
              ),
              MetricStatCard(
                label: AppStrings.high24h,
                value: AppFormatters.formatPrice(coin.high24h),
                icon: Icons.trending_up_rounded,
              ),
              MetricStatCard(
                label: AppStrings.low24h,
                value: AppFormatters.formatPrice(coin.low24h),
                icon: Icons.trending_down_rounded,
              ),
              MetricStatCard(
                label: AppStrings.allTimeHigh,
                value: AppFormatters.formatPrice(coin.ath),
                icon: Icons.emoji_events_outlined,
              ),
              MetricStatCard(
                label: AppStrings.allTimeLow,
                value: AppFormatters.formatPrice(coin.atl),
                icon: Icons.south_east_rounded,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.lg),
          Text(AppStrings.supplySection, style: textTheme.titleLarge),
          const SizedBox(height: AppSizes.sm),
          SupplyProgressBar(
            symbol: coin.symbol,
            circulatingSupply: coin.circulatingSupply,
            totalSupply: coin.totalSupply,
            maxSupply: coin.maxSupply,
            progress: coin.supplyProgress,
          ),
          const SizedBox(height: AppSizes.lg),
          Text(
            '${AppStrings.aboutSection} ${coin.name}',
            style: textTheme.titleLarge,
          ),
          const SizedBox(height: AppSizes.sm),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Text(
                (detail != null && detail.description.isNotEmpty)
                    ? detail.description
                    : AppStrings.noDescription,
                style: textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ),
          ),
          const SizedBox(height: AppSizes.xl),
        ],
      ),
    );
  }
}
