import 'dart:async';

import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_bloc.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_event.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_state.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_event.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_state.dart';
import 'package:crypto_currency/presentation/screens/coin_detail_screen.dart';
import 'package:crypto_currency/presentation/widgets/animated_entrance.dart';
import 'package:crypto_currency/presentation/widgets/app_state_views.dart';
import 'package:crypto_currency/presentation/widgets/coin_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Markets screen with search, filtering, sorting, pull-to-refresh,
/// and dedicated loading/error/empty states.
class MarketsScreen extends StatefulWidget {
  const MarketsScreen({super.key});

  @override
  State<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends State<MarketsScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      context.read<MarketsBloc>().add(MarketsSearchChanged(value));
    });
  }

  void _openCoinDetail(CoinEntity coin) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CoinDetailScreen(
          coinId: coin.id,
          initialCoin: coin,
        ),
      ),
    );
  }

  void _openSortSheet(MarketQuery query) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return _SortBottomSheet(
          currentSortBy: query.sortBy,
          currentSortOrder: query.sortOrder,
          onApply: (sortBy, sortOrder) {
            Navigator.of(sheetContext).pop();
            context.read<MarketsBloc>().add(
                  MarketsSortChanged(sortBy: sortBy, sortOrder: sortOrder),
                );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MarketsBloc, MarketsState>(
      builder: (context, marketState) {
        return Column(
          children: [
            _buildControlsHeader(context, marketState),
            Expanded(
              child: switch (marketState.status) {
                MarketsStatus.initial ||
                MarketsStatus.loading =>
                  const AppLoadingList(),
                MarketsStatus.failure => AppErrorView(
                    message: marketState.errorMessage ?? AppStrings.errorTitle,
                    onRetry: () => context
                        .read<MarketsBloc>()
                        .add(const MarketsStarted()),
                  ),
                MarketsStatus.empty => AppEmptyView(
                    icon: Icons.search_off_rounded,
                    title: AppStrings.emptySearchTitle,
                    subtitle: AppStrings.emptySearchSubtitle,
                    actionLabel: marketState.query.hasActiveFilters
                        ? AppStrings.resetFilters
                        : AppStrings.retry,
                    onAction: () {
                      _searchController.clear();
                      context.read<MarketsBloc>().add(
                            marketState.query.hasActiveFilters
                                ? const MarketsFiltersReset()
                                : const MarketsRefreshed(),
                          );
                    },
                  ),
                MarketsStatus.loaded => _buildCoinList(context, marketState),
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildControlsHeader(BuildContext context, MarketsState state) {
    final query = state.query;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.md,
        AppSizes.xs,
        AppSizes.md,
        AppSizes.xs,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: AppStrings.searchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              context
                                  .read<MarketsBloc>()
                                  .add(const MarketsSearchChanged(''));
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.xs),
              IconButton.filledTonal(
                onPressed: () => _openSortSheet(query),
                tooltip: AppStrings.sortLabel,
                icon: const Icon(Icons.swap_vert_rounded),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ...MarketFilter.values.map((filter) {
                  final selected = query.filter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSizes.xs),
                    child: FilterChip(
                      selected: selected,
                      label: Text(_filterLabel(filter)),
                      onSelected: (_) => context
                          .read<MarketsBloc>()
                          .add(MarketsFilterChanged(filter)),
                    ),
                  );
                }),
                if (state.status == MarketsStatus.loaded)
                  _DataSourcePill(source: state.dataSource),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoinList(BuildContext context, MarketsState marketState) {
    final textTheme = Theme.of(context).textTheme;
    return BlocBuilder<WatchlistBloc, WatchlistState>(
      builder: (context, watchState) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.lg,
                vertical: AppSizes.xxs,
              ),
              child: Row(
                children: [
                  Text('#', style: textTheme.labelSmall),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Text('Pair / Cap', style: textTheme.labelSmall),
                  ),
                  Text('7D', style: textTheme.labelSmall),
                  const SizedBox(width: AppSizes.xl),
                  Text('Last Price', style: textTheme.labelSmall),
                  const SizedBox(width: AppSizes.lg),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<MarketsBloc>().add(const MarketsRefreshed());
                },
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.md,
                    AppSizes.xxs,
                    AppSizes.md,
                    AppSizes.lg,
                  ),
                  itemCount: marketState.coins.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSizes.xs),
                  itemBuilder: (context, index) {
                    final coin = marketState.coins[index];
                    final isSaved = watchState.isSaved(coin.id);
                    return AnimatedEntrance(
                      delayMs: (index * 25).clamp(0, 220),
                      offsetY: 10,
                      child: CoinListTile(
                        coin: coin,
                        isWatchlisted: isSaved,
                        heroTagPrefix: 'market',
                        onTap: () => _openCoinDetail(coin),
                        onWatchlistTap: () {
                          context
                              .read<WatchlistBloc>()
                              .add(WatchlistToggled(coin.id));
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String _filterLabel(MarketFilter filter) {
    return switch (filter) {
      MarketFilter.all => AppStrings.filterAll,
      MarketFilter.top10 => AppStrings.filterTop10,
      MarketFilter.gainers => AppStrings.filterGainers,
      MarketFilter.losers => AppStrings.filterLosers,
    };
  }
}

class _DataSourcePill extends StatelessWidget {
  const _DataSourcePill({required this.source});

  final DataSourceType source;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (source) {
      DataSourceType.live => (AppStrings.dataSourceLive, AppColors.bullish),
      DataSourceType.cache => (AppStrings.dataSourceCache, AppColors.primary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: AppSizes.fontXs,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SortBottomSheet extends StatefulWidget {
  const _SortBottomSheet({
    required this.currentSortBy,
    required this.currentSortOrder,
    required this.onApply,
  });

  final MarketSortBy currentSortBy;
  final SortOrder currentSortOrder;
  final void Function(MarketSortBy sortBy, SortOrder sortOrder) onApply;

  @override
  State<_SortBottomSheet> createState() => _SortBottomSheetState();
}

class _SortBottomSheetState extends State<_SortBottomSheet> {
  late MarketSortBy _sortBy = widget.currentSortBy;
  late SortOrder _sortOrder = widget.currentSortOrder;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.md,
          0,
          AppSizes.md,
          AppSizes.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.sortLabel, style: textTheme.titleLarge),
            const SizedBox(height: AppSizes.sm),
            SegmentedButton<SortOrder>(
              segments: const [
                ButtonSegment(
                  value: SortOrder.ascending,
                  label: Text(AppStrings.ascending),
                  icon: Icon(Icons.arrow_upward_rounded, size: 16),
                ),
                ButtonSegment(
                  value: SortOrder.descending,
                  label: Text(AppStrings.descending),
                  icon: Icon(Icons.arrow_downward_rounded, size: 16),
                ),
              ],
              selected: {_sortOrder},
              onSelectionChanged: (values) {
                setState(() => _sortOrder = values.first);
              },
            ),
            const SizedBox(height: AppSizes.xs),
            ...MarketSortBy.values.map((option) {
              return RadioListTile<MarketSortBy>(
                value: option,
                groupValue: _sortBy,
                title: Text(_sortLabel(option)),
                dense: true,
                visualDensity: VisualDensity.compact,
                contentPadding: EdgeInsets.zero,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _sortBy = value);
                  }
                },
              );
            }),
            const SizedBox(height: AppSizes.sm),
            FilledButton(
              onPressed: () => widget.onApply(_sortBy, _sortOrder),
              child: const Text('Apply Sort'),
            ),
          ],
        ),
      ),
    );
  }

  String _sortLabel(MarketSortBy sort) {
    return switch (sort) {
      MarketSortBy.rank => AppStrings.sortRank,
      MarketSortBy.price => AppStrings.sortPrice,
      MarketSortBy.change24h => AppStrings.sortChange24h,
      MarketSortBy.volume => AppStrings.sortVolume,
      MarketSortBy.marketCap => AppStrings.sortMarketCap,
    };
  }
}
