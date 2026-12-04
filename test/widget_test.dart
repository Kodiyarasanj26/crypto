import 'package:bloc_test/bloc_test.dart';
import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/theme/app_theme.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_bloc.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_event.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_state.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_event.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_state.dart';
import 'package:crypto_currency/presentation/screens/markets_screen.dart';
import 'package:crypto_currency/presentation/screens/watchlist_screen.dart';
import 'package:crypto_currency/presentation/widgets/interactive_price_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMarketsBloc extends MockBloc<MarketsEvent, MarketsState>
    implements MarketsBloc {}

class MockWatchlistBloc extends MockBloc<WatchlistEvent, WatchlistState>
    implements WatchlistBloc {}

void main() {
  late MockMarketsBloc marketsBloc;
  late MockWatchlistBloc watchlistBloc;

  const btc = CoinEntity(
    id: 'bitcoin',
    symbol: 'btc',
    name: 'Bitcoin',
    image: '',
    currentPrice: 95420.15,
    marketCap: 1889400000000,
    marketCapRank: 1,
    totalVolume: 48250000000,
    high24h: 96850,
    low24h: 93110,
    priceChange24h: 2145.32,
    priceChangePercentage24h: 2.3,
    circulatingSupply: 19800450,
    totalSupply: 21000000,
    maxSupply: 21000000,
    ath: 108135,
    atl: 67.81,
    sparklineIn7d: [92000, 93500, 95420],
  );

  setUp(() {
    marketsBloc = MockMarketsBloc();
    watchlistBloc = MockWatchlistBloc();
    when(() => watchlistBloc.state).thenReturn(
      const WatchlistState(status: WatchlistStatus.empty),
    );
  });

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.darkTheme,
      home: MultiBlocProvider(
        providers: [
          BlocProvider<MarketsBloc>.value(value: marketsBloc),
          BlocProvider<WatchlistBloc>.value(value: watchlistBloc),
        ],
        child: Scaffold(body: child),
      ),
    );
  }

  testWidgets('MarketsScreen renders loaded coins and toggles watchlist',
      (tester) async {
    when(() => marketsBloc.state).thenReturn(
      const MarketsState(
        status: MarketsStatus.loaded,
        coins: [btc],
        query: MarketQuery(),
        dataSource: DataSourceType.live,
      ),
    );

    await tester.pumpWidget(wrap(const MarketsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('BTC/USDT'), findsOneWidget);
    expect(find.textContaining('Bitcoin'), findsOneWidget);
    expect(find.text('\$95,420.15'), findsOneWidget);
    expect(find.text('2.30%'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_border_rounded));
    verify(() => watchlistBloc.add(const WatchlistToggled('bitcoin'))).called(1);
  });

  testWidgets('MarketsScreen renders error state and triggers retry',
      (tester) async {
    when(() => marketsBloc.state).thenReturn(
      const MarketsState(
        status: MarketsStatus.failure,
        errorMessage: 'Connection failed',
      ),
    );

    await tester.pumpWidget(wrap(const MarketsScreen()));

    expect(find.text(AppStrings.errorTitle), findsOneWidget);
    expect(find.text('Connection failed'), findsOneWidget);

    await tester.tap(find.text(AppStrings.retry));
    verify(() => marketsBloc.add(const MarketsStarted())).called(1);
  });

  testWidgets('WatchlistScreen renders empty state CTA', (tester) async {
    var navigated = false;
    await tester.pumpWidget(
      wrap(WatchlistScreen(onBrowseMarkets: () => navigated = true)),
    );

    expect(find.text(AppStrings.emptyWatchlistTitle), findsOneWidget);
    await tester.tap(find.text(AppStrings.browseMarkets));
    expect(navigated, isTrue);
  });

  testWidgets('MarketsScreen sort bottom sheet opens without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(402, 787);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    when(() => marketsBloc.state).thenReturn(
      const MarketsState(
        status: MarketsStatus.loaded,
        coins: [btc],
        query: MarketQuery(),
        dataSource: DataSourceType.live,
      ),
    );

    await tester.pumpWidget(wrap(const MarketsScreen()));
    await tester.tap(find.byIcon(Icons.swap_vert_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Apply Sort'), findsOneWidget);
    await tester.tap(find.text(AppStrings.sortPrice));
    await tester.tap(find.text('Apply Sort'));
    await tester.pumpAndSettle();

    verify(
      () => marketsBloc.add(
        const MarketsSortChanged(
          sortBy: MarketSortBy.price,
          sortOrder: SortOrder.ascending,
        ),
      ),
    ).called(1);
  });

  testWidgets('InteractivePriceChart switches between Area and Candles modes',
      (tester) async {
    final points = List.generate(
      24,
      (i) => ChartPointEntity(
        timestampMs: 1700000000000 + i * 3600000,
        price: 94000 + (i * 120) + (i.isEven ? 240.0 : -110.0),
      ),
    );

    ChartTimeframe selected = ChartTimeframe.day7;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: InteractivePriceChart(
              points: points,
              selectedTimeframe: selected,
              onTimeframeSelected: (tf) => selected = tf,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.chartLineMode), findsOneWidget);
    expect(find.text(AppStrings.chartCandleMode), findsOneWidget);

    await tester.tap(find.text(AppStrings.chartCandleMode));
    await tester.pumpAndSettle();

    await tester.tap(find.text('1M'));
    expect(selected, ChartTimeframe.day30);
  });
}
