import 'package:bloc_test/bloc_test.dart';
import 'package:crypto_currency/core/error/failures.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_bloc.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_event.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_state.dart';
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

  setUpAll(() {
    registerFallbackValue(const MarketQuery());
  });

  setUp(() {
    repository = MockMarketRepository();
  });

  group('MarketsBloc', () {
    blocTest<MarketsBloc, MarketsState>(
      'emits [loading, loaded] when MarketsStarted succeeds',
      build: () {
        when(
          () => repository.getCoins(
            query: any(named: 'query'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer(
          (_) async => const MarketResult(
            data: [btc],
            source: DataSourceType.live,
          ),
        );
        return MarketsBloc(marketRepository: repository);
      },
      act: (bloc) => bloc.add(const MarketsStarted()),
      expect: () => const [
        MarketsState(status: MarketsStatus.loading),
        MarketsState(
          status: MarketsStatus.loaded,
          coins: [btc],
          dataSource: DataSourceType.live,
        ),
      ],
    );

    blocTest<MarketsBloc, MarketsState>(
      'emits [loading, empty] when repository returns no coins',
      build: () {
        when(
          () => repository.getCoins(
            query: any(named: 'query'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer(
          (_) async => const MarketResult(
            data: [],
            source: DataSourceType.live,
          ),
        );
        return MarketsBloc(marketRepository: repository);
      },
      act: (bloc) => bloc.add(const MarketsStarted()),
      expect: () => const [
        MarketsState(status: MarketsStatus.loading),
        MarketsState(
          status: MarketsStatus.empty,
          coins: [],
          dataSource: DataSourceType.live,
        ),
      ],
    );

    blocTest<MarketsBloc, MarketsState>(
      'emits [loading, failure] when repository throws NetworkFailure',
      build: () {
        when(
          () => repository.getCoins(
            query: any(named: 'query'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenThrow(const NetworkFailure('No internet'));
        return MarketsBloc(marketRepository: repository);
      },
      act: (bloc) => bloc.add(const MarketsStarted()),
      expect: () => const [
        MarketsState(status: MarketsStatus.loading),
        MarketsState(
          status: MarketsStatus.failure,
          errorMessage: 'No internet',
        ),
      ],
    );
  });
}
