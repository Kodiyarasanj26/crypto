import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_event.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_state.dart';
import 'package:crypto_currency/presentation/screens/coin_detail_screen.dart';
import 'package:crypto_currency/presentation/widgets/app_state_views.dart';
import 'package:crypto_currency/presentation/widgets/coin_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Watchlist screen tracking user-starred assets with swipe-to-remove,
/// pull-to-refresh, and dedicated empty/error/loading states.
class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({
    super.key,
    required this.onBrowseMarkets,
  });

  final VoidCallback onBrowseMarkets;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, state) {
        return switch (state.status) {
          WatchlistStatus.initial ||
          WatchlistStatus.loading =>
            const AppLoadingList(itemCount: 4),
          WatchlistStatus.failure => AppErrorView(
              message: state.errorMessage ?? AppStrings.errorTitle,
              onRetry: () =>
                  context.read<WatchlistBloc>().add(const WatchlistStarted()),
            ),
          WatchlistStatus.empty => AppEmptyView(
              icon: Icons.star_outline_rounded,
              title: AppStrings.emptyWatchlistTitle,
              subtitle: AppStrings.emptyWatchlistSubtitle,
              actionLabel: AppStrings.browseMarkets,
              onAction: onBrowseMarkets,
            ),
          WatchlistStatus.loaded => RefreshIndicator(
              onRefresh: () async {
                context.read<WatchlistBloc>().add(const WatchlistRefreshed());
              },
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSizes.md),
                itemCount: state.coins.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.xs),
                itemBuilder: (context, index) {
                  final coin = state.coins[index];
                  return Dismissible(
                    key: ValueKey(coin.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: AppSizes.lg),
                      decoration: BoxDecoration(
                        color: AppColors.bearish,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (_) {
                      context
                          .read<WatchlistBloc>()
                          .add(WatchlistRemoved(coin.id));
                    },
                    child: CoinListTile(
                      coin: coin,
                      isWatchlisted: true,
                      heroTagPrefix: 'watchlist',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CoinDetailScreen(
                              coinId: coin.id,
                              initialCoin: coin,
                              heroTagPrefix: 'watchlist',
                            ),
                          ),
                        );
                      },
                      onWatchlistTap: () {
                        context
                            .read<WatchlistBloc>()
                            .add(WatchlistRemoved(coin.id));
                      },
                    ),
                  );
                },
              ),
            ),
        };
      },
    );
  }
}
