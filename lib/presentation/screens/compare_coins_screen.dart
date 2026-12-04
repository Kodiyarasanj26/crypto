import 'dart:math' as math;

import 'package:crypto_currency/core/constants/app_colors.dart';
import 'package:crypto_currency/core/constants/app_sizes.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/di/injection_container.dart';
import 'package:crypto_currency/core/utils/app_formatters.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/presentation/blocs/compare/compare_cubit.dart';
import 'package:crypto_currency/presentation/blocs/compare/compare_state.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_bloc.dart';
import 'package:crypto_currency/presentation/widgets/animated_entrance.dart';
import 'package:crypto_currency/presentation/widgets/app_state_views.dart';
import 'package:crypto_currency/presentation/widgets/coin_avatar.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Side-by-side crypto research comparison view plotting normalized % return
/// and relative valuation/liquidity metrics for any two assets.
class CompareCoinsScreen extends StatelessWidget {
  const CompareCoinsScreen({
    super.key,
    required this.availableCoins,
    this.initialCoinA,
  });

  final List<CoinEntity> availableCoins;
  final CoinEntity? initialCoinA;

  static Future<void> open(
    BuildContext context, {
    CoinEntity? initialCoinA,
  }) {
    final coins = context.read<MarketsBloc>().state.coins;
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CompareCoinsScreen(
          availableCoins: coins,
          initialCoinA: initialCoinA,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CompareCubit>(
      create: (_) => sl<CompareCubit>()
        ..initialize(
          availableCoins: availableCoins,
          initialCoinA: initialCoinA,
        ),
      child: _CompareCoinsView(availableCoins: availableCoins),
    );
  }
}

class _CompareCoinsView extends StatelessWidget {
  const _CompareCoinsView({required this.availableCoins});

  final List<CoinEntity> availableCoins;

  static const Color _seriesAColor = AppColors.primary;
  static const Color _seriesBColor = AppColors.accentBlue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.compareTitle)),
      body: availableCoins.length < 2
          ? const AppEmptyView(
              icon: Icons.compare_arrows_rounded,
              title: 'Markets data loading',
              subtitle:
                  'Load at least two coins in Markets before comparing assets.',
            )
          : BlocBuilder<CompareCubit, CompareState>(
              builder: (context, state) {
                final coinA = state.coinA;
                final coinB = state.coinB;
                if (coinA == null || coinB == null) {
                  return const AppLoadingList(itemCount: 4);
                }

                return ListView(
                  padding: const EdgeInsets.all(AppSizes.md),
                  children: [
                    Text(
                      AppStrings.compareSubtitle,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSizes.sm),
                    _SelectorRow(
                      coinA: coinA,
                      coinB: coinB,
                      colorA: _seriesAColor,
                      colorB: _seriesBColor,
                      onTapA: () => _pickCoin(
                        context,
                        onSelected: (c) =>
                            context.read<CompareCubit>().selectCoinA(c),
                      ),
                      onTapB: () => _pickCoin(
                        context,
                        onSelected: (c) =>
                            context.read<CompareCubit>().selectCoinB(c),
                      ),
                      onSwap: () => context.read<CompareCubit>().swapCoins(),
                    ),
                    const SizedBox(height: AppSizes.md),
                    AnimatedEntrance(
                      delayMs: 40,
                      child: _NormalizedChartCard(
                        state: state,
                        colorA: _seriesAColor,
                        colorB: _seriesBColor,
                      ),
                    ),
                    const SizedBox(height: AppSizes.lg),
                    AnimatedEntrance(
                      delayMs: 90,
                      child: _MetricsComparisonCard(
                        coinA: coinA,
                        coinB: coinB,
                        colorA: _seriesAColor,
                        colorB: _seriesBColor,
                      ),
                    ),
                    const SizedBox(height: AppSizes.xl),
                  ],
                );
              },
            ),
    );
  }

  Future<void> _pickCoin(
    BuildContext context, {
    required ValueChanged<CoinEntity> onSelected,
  }) async {
    final chosen = await showModalBottomSheet<CoinEntity>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CoinPickerSheet(coins: availableCoins),
    );
    if (chosen != null) {
      onSelected(chosen);
    }
  }
}

class _SelectorRow extends StatelessWidget {
  const _SelectorRow({
    required this.coinA,
    required this.coinB,
    required this.colorA,
    required this.colorB,
    required this.onTapA,
    required this.onTapB,
    required this.onSwap,
  });

  final CoinEntity coinA;
  final CoinEntity coinB;
  final Color colorA;
  final Color colorB;
  final VoidCallback onTapA;
  final VoidCallback onTapB;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CoinChipCard(
            coin: coinA,
            accentColor: colorA,
            onTap: onTapA,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
          child: IconButton.filledTonal(
            onPressed: onSwap,
            tooltip: 'Swap assets',
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ),
        Expanded(
          child: _CoinChipCard(
            coin: coinB,
            accentColor: colorB,
            onTap: onTapB,
          ),
        ),
      ],
    );
  }
}

class _CoinChipCard extends StatelessWidget {
  const _CoinChipCard({
    required this.coin,
    required this.accentColor,
    required this.onTap,
  });

  final CoinEntity coin;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.sm),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 30,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
              const SizedBox(width: AppSizes.xs),
              CoinAvatar(
                imageUrl: coin.image,
                symbol: coin.symbol,
                size: AppSizes.coinIconSm,
              ),
              const SizedBox(width: AppSizes.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      coin.symbol.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: AppSizes.fontMd,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      AppFormatters.formatPrice(coin.currentPrice),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _NormalizedChartCard extends StatelessWidget {
  const _NormalizedChartCard({
    required this.state,
    required this.colorA,
    required this.colorB,
  });

  final CompareState state;
  final Color colorA;
  final Color colorB;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final coinA = state.coinA!;
    final coinB = state.coinB!;

    final normA = CompareState.normalizeReturns(state.seriesA);
    final normB = CompareState.normalizeReturns(state.seriesB);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _ReturnLegend(
                  symbol: coinA.symbol,
                  color: colorA,
                  returnPct: state.returnPercentA,
                ),
                const SizedBox(width: AppSizes.md),
                _ReturnLegend(
                  symbol: coinB.symbol,
                  color: colorB,
                  returnPct: state.returnPercentB,
                ),
              ],
            ),
            const SizedBox(height: AppSizes.md),
            SizedBox(
              height: 210,
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator.adaptive())
                  : state.errorMessage != null
                      ? AppErrorView(
                          message: state.errorMessage!,
                          onRetry: () => context.read<CompareCubit>().retry(),
                        )
                      : (normA.length < 2 || normB.length < 2)
                          ? Center(
                              child: Text(
                                'Comparison chart unavailable',
                                style: textTheme.bodyMedium,
                              ),
                            )
                          : _buildOverlayChart(context, normA, normB),
            ),
            const SizedBox(height: AppSizes.md),
            Row(
              children: ChartTimeframe.values.map((tf) {
                final selected = tf == state.timeframe;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () =>
                          context.read<CompareCubit>().changeTimeframe(tf),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(vertical: AppSizes.xs),
                        decoration: BoxDecoration(
                          color: selected
                              ? colorScheme.primary
                              : colorScheme.surfaceContainerHighest,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusSm),
                          border: Border.all(
                            color: selected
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
                            color: selected
                                ? colorScheme.onPrimary
                                : textTheme.bodyMedium?.color,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(growable: false),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverlayChart(
    BuildContext context,
    List<double> normA,
    List<double> normB,
  ) {
    final len = math.min(normA.length, normB.length);
    final spotsA = List.generate(len, (i) => FlSpot(i.toDouble(), normA[i]));
    final spotsB = List.generate(len, (i) => FlSpot(i.toDouble(), normB[i]));
    final allVals = [...normA.take(len), ...normB.take(len)];
    final minY = allVals.reduce(math.min);
    final maxY = allVals.reduce(math.max);
    final range = (maxY - minY) == 0 ? 5.0 : (maxY - minY);
    final pad = range * 0.14;
    final outlineColor = Theme.of(context).colorScheme.outline;
    final textTheme = Theme.of(context).textTheme;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (len - 1).toDouble(),
        minY: minY - pad,
        maxY: maxY + pad,
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: 0,
              color: outlineColor,
              strokeWidth: 1,
              dashArray: const [4, 4],
            ),
          ],
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: range / 3,
          getDrawingHorizontalLine: (_) => FlLine(
            color: outlineColor.withValues(alpha: 0.25),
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
              reservedSize: 48,
              interval: range / 2,
              getTitlesWidget: (val, _) => Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  AppFormatters.formatPercentage(val),
                  style: textTheme.labelSmall?.copyWith(fontSize: 10),
                ),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: spotsA,
            isCurved: true,
            color: colorA,
            barWidth: 2.4,
            dotData: const FlDotData(show: false),
          ),
          LineChartBarData(
            spots: spotsB,
            isCurved: true,
            color: colorB,
            barWidth: 2.4,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}

class _ReturnLegend extends StatelessWidget {
  const _ReturnLegend({
    required this.symbol,
    required this.color,
    required this.returnPct,
  });

  final String symbol;
  final Color color;
  final double returnPct;

  @override
  Widget build(BuildContext context) {
    final trendColor = returnPct >= 0 ? AppColors.bullish : AppColors.bearish;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          symbol.toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: AppSizes.fontSm,
              ),
        ),
        const SizedBox(width: 6),
        Text(
          AppFormatters.formatPercentage(returnPct),
          style: TextStyle(
            color: trendColor,
            fontSize: AppSizes.fontSm,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MetricsComparisonCard extends StatelessWidget {
  const _MetricsComparisonCard({
    required this.coinA,
    required this.coinB,
    required this.colorA,
    required this.colorB,
  });

  final CoinEntity coinA;
  final CoinEntity coinB;
  final Color colorA;
  final Color colorB;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final liqA = coinA.marketCap > 0
        ? (coinA.totalVolume / coinA.marketCap) * 100
        : 0.0;
    final liqB = coinB.marketCap > 0
        ? (coinB.totalVolume / coinB.marketCap) * 100
        : 0.0;

    final athDropA = coinA.ath > 0
        ? ((coinA.currentPrice - coinA.ath) / coinA.ath) * 100
        : 0.0;
    final athDropB = coinB.ath > 0
        ? ((coinB.currentPrice - coinB.ath) / coinB.ath) * 100
        : 0.0;

    final capRatio = (coinA.marketCap > 0 && coinB.marketCap > 0)
        ? coinA.marketCap >= coinB.marketCap
            ? '${coinA.symbol.toUpperCase()} is ${(coinA.marketCap / coinB.marketCap).toStringAsFixed(2)}x larger'
            : '${coinB.symbol.toUpperCase()} is ${(coinB.marketCap / coinA.marketCap).toStringAsFixed(2)}x larger'
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    coinA.symbol.toUpperCase(),
                    style: textTheme.titleMedium?.copyWith(color: colorA),
                  ),
                ),
                Text(
                  AppStrings.vsLabel,
                  style: textTheme.labelSmall,
                ),
                Expanded(
                  child: Text(
                    coinB.symbol.toUpperCase(),
                    textAlign: TextAlign.end,
                    style: textTheme.titleMedium?.copyWith(color: colorB),
                  ),
                ),
              ],
            ),
            if (capRatio != null) ...[
              const SizedBox(height: AppSizes.xs),
              Text(
                capRatio,
                textAlign: TextAlign.center,
                style: textTheme.labelSmall,
              ),
            ],
            const Divider(height: AppSizes.lg),
            _CompareRow(
              label: AppStrings.marketCap,
              left: AppFormatters.formatCompactCurrency(coinA.marketCap),
              right: AppFormatters.formatCompactCurrency(coinB.marketCap),
              leftWins: coinA.marketCap > coinB.marketCap,
            ),
            _CompareRow(
              label: AppStrings.volume24h,
              left: AppFormatters.formatCompactCurrency(coinA.totalVolume),
              right: AppFormatters.formatCompactCurrency(coinB.totalVolume),
              leftWins: coinA.totalVolume > coinB.totalVolume,
            ),
            _CompareRow(
              label: AppStrings.liquidityRatio,
              left: AppFormatters.formatPercentage(liqA, includeSign: false),
              right: AppFormatters.formatPercentage(liqB, includeSign: false),
              leftWins: liqA > liqB,
            ),
            _CompareRow(
              label: AppStrings.fromAth,
              left: AppFormatters.formatPercentage(athDropA),
              right: AppFormatters.formatPercentage(athDropB),
              leftWins: athDropA > athDropB,
            ),
            _CompareRow(
              label: '24h Change',
              left: AppFormatters.formatPercentage(coinA.priceChangePercentage24h),
              right:
                  AppFormatters.formatPercentage(coinB.priceChangePercentage24h),
              leftWins:
                  coinA.priceChangePercentage24h > coinB.priceChangePercentage24h,
              showDivider: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompareRow extends StatelessWidget {
  const _CompareRow({
    required this.label,
    required this.left,
    required this.right,
    required this.leftWins,
    this.showDivider = true,
  });

  final String label;
  final String left;
  final String right;
  final bool leftWins;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  left,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: leftWins ? FontWeight.w700 : FontWeight.w500,
                    color: leftWins ? AppColors.bullish : null,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
                child: Text(label, style: textTheme.bodySmall),
              ),
              Expanded(
                child: Text(
                  right,
                  textAlign: TextAlign.end,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: !leftWins ? FontWeight.w700 : FontWeight.w500,
                    color: !leftWins ? AppColors.bullish : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}

class _CoinPickerSheet extends StatefulWidget {
  const _CoinPickerSheet({required this.coins});

  final List<CoinEntity> coins;

  @override
  State<_CoinPickerSheet> createState() => _CoinPickerSheetState();
}

class _CoinPickerSheetState extends State<_CoinPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = _query.trim().isEmpty
        ? widget.coins
        : widget.coins
            .where(
              (c) =>
                  c.name.toLowerCase().contains(_query.toLowerCase()) ||
                  c.symbol.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList(growable: false);

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.65,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: AppStrings.searchHint,
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.sm),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final coin = filtered[index];
                  return ListTile(
                    leading: CoinAvatar(
                      imageUrl: coin.image,
                      symbol: coin.symbol,
                      size: AppSizes.coinIconSm,
                    ),
                    title: Text('${coin.name} (${coin.symbol.toUpperCase()})'),
                    trailing: Text(AppFormatters.formatPrice(coin.currentPrice)),
                    onTap: () => Navigator.of(context).pop(coin),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
