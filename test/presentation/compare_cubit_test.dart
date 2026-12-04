import 'package:bloc_test/bloc_test.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/presentation/blocs/compare/compare_cubit.dart';
import 'package:crypto_currency/presentation/blocs/compare/compare_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMarketRepository extends Mock implements MarketRepository {}

void main() {
  late MockMarketRepository repository;

  const btc = CoinEntity(
    id: 'bitcoin',
    symbol: 'btc',
    name: 'Bitcoin',
    image: '',
    currentPrice: 95000,
    marketCap: 1800000000000,
    marketCapRank: 1,
    totalVolume: 48000000000,
    high24h: 96000,
    low24h: 93000,
    priceChange24h: 2000,
    priceChangePercentage24h: 2.3,
    circulatingSupply: 19800000,
    totalSupply: 21000000,
    maxSupply: 21000000,
    ath: 108000,
    atl: 67,
    sparklineIn7d: [92000, 95000],
  );

  const eth = CoinEntity(
    id: 'ethereum',
    symbol: 'eth',
    name: 'Ethereum',
    image: '',
    currentPrice: 3400,
    marketCap: 410000000000,
    marketCapRank: 2,
    totalVolume: 21000000000,
    high24h: 3500,
    low24h: 3300,
    priceChange24h: 100,
    priceChangePercentage24h: 3.1,
    circulatingSupply: 120000000,
    totalSupply: 120000000,
    maxSupply: null,
    ath: 4878,
    atl: 0.43,
    sparklineIn7d: [3200, 3400],
  );

  setUpAll(() {
    registerFallbackValue(ChartTimeframe.day7);
  });

  setUp(() {
    repository = MockMarketRepository();
  });

  group('CompareCubit & CompareState', () {
    test('normalizes price series into percentage returns from initial point',
        () {
      const points = [
        ChartPointEntity(timestampMs: 1, price: 100),
        ChartPointEntity(timestampMs: 2, price: 110),
        ChartPointEntity(timestampMs: 3, price: 95),
      ];
      expect(CompareState.normalizeReturns(points), [0.0, 10.0, -5.0]);
    });

    blocTest<CompareCubit, CompareState>(
      'loads normalized comparison series for two coins and swaps cleanly',
      build: () {
        when(
          () => repository.getCoinChart(
            'bitcoin',
            timeframe: any(named: 'timeframe'),
          ),
        ).thenAnswer(
          (_) async => const MarketResult(
            data: [
              ChartPointEntity(timestampMs: 1, price: 90000),
              ChartPointEntity(timestampMs: 2, price: 95000),
            ],
            source: DataSourceType.live,
          ),
        );
        when(
          () => repository.getCoinChart(
            'ethereum',
            timeframe: any(named: 'timeframe'),
          ),
        ).thenAnswer(
          (_) async => const MarketResult(
            data: [
              ChartPointEntity(timestampMs: 1, price: 3000),
              ChartPointEntity(timestampMs: 2, price: 3400),
            ],
            source: DataSourceType.live,
          ),
        );
        return CompareCubit(marketRepository: repository);
      },
      act: (cubit) async {
        await cubit.initialize(availableCoins: const [btc, eth]);
        await cubit.swapCoins();
      },
      verify: (cubit) {
        expect(cubit.state.coinA, eth);
        expect(cubit.state.coinB, btc);
        expect(cubit.state.returnPercentA, closeTo(13.33, 0.01));
        expect(cubit.state.returnPercentB, closeTo(5.56, 0.01));
      },
    );
  });
}
