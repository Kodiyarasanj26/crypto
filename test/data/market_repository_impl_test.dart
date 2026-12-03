import 'package:crypto_currency/data/repositories/market_repository_impl.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sampleCoins = [
    const CoinEntity(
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
      priceChangePercentage24h: 2.15,
      circulatingSupply: 19800000,
      totalSupply: 21000000,
      maxSupply: 21000000,
      ath: 108000,
      atl: 67,
      sparklineIn7d: [91000, 93000, 95000],
    ),
    const CoinEntity(
      id: 'dogecoin',
      symbol: 'doge',
      name: 'Dogecoin',
      image: '',
      currentPrice: 0.34,
      marketCap: 50000000000,
      marketCapRank: 7,
      totalVolume: 3400000000,
      high24h: 0.36,
      low24h: 0.32,
      priceChange24h: -0.01,
      priceChangePercentage24h: -3.9,
      circulatingSupply: 147000000000,
      totalSupply: 147000000000,
      maxSupply: null,
      ath: 0.73,
      atl: 0.0001,
      sparklineIn7d: [0.36, 0.35, 0.34],
    ),
    const CoinEntity(
      id: 'sui',
      symbol: 'sui',
      name: 'Sui',
      image: '',
      currentPrice: 4.28,
      marketCap: 12500000000,
      marketCapRank: 13,
      totalVolume: 1620000000,
      high24h: 4.45,
      low24h: 3.92,
      priceChange24h: 0.37,
      priceChangePercentage24h: 9.46,
      circulatingSupply: 2930000000,
      totalSupply: 10000000000,
      maxSupply: 10000000000,
      ath: 4.91,
      atl: 0.36,
      sparklineIn7d: [3.9, 4.1, 4.28],
    ),
  ];

  group('MarketRepositoryImpl.applyQuery', () {
    test('filters by search query across name and symbol', () {
      final result = MarketRepositoryImpl.applyQuery(
        sampleCoins,
        const MarketQuery(search: 'doge'),
      );
      expect(result.length, 1);
      expect(result.first.id, 'dogecoin');
    });

    test('filters by gainers, losers, and top10', () {
      final gainers = MarketRepositoryImpl.applyQuery(
        sampleCoins,
        const MarketQuery(filter: MarketFilter.gainers),
      );
      expect(gainers.map((c) => c.id), ['bitcoin', 'sui']);

      final losers = MarketRepositoryImpl.applyQuery(
        sampleCoins,
        const MarketQuery(filter: MarketFilter.losers),
      );
      expect(losers.map((c) => c.id), ['dogecoin']);

      final top10 = MarketRepositoryImpl.applyQuery(
        sampleCoins,
        const MarketQuery(filter: MarketFilter.top10),
      );
      expect(top10.map((c) => c.id), ['bitcoin', 'dogecoin']);
    });

    test('sorts by price and 24h change descending', () {
      final byChangeDesc = MarketRepositoryImpl.applyQuery(
        sampleCoins,
        const MarketQuery(
          sortBy: MarketSortBy.change24h,
          sortOrder: SortOrder.descending,
        ),
      );
      expect(byChangeDesc.map((c) => c.id), ['sui', 'bitcoin', 'dogecoin']);

      final byPriceAsc = MarketRepositoryImpl.applyQuery(
        sampleCoins,
        const MarketQuery(
          sortBy: MarketSortBy.price,
          sortOrder: SortOrder.ascending,
        ),
      );
      expect(byPriceAsc.map((c) => c.id), ['dogecoin', 'sui', 'bitcoin']);
    });
  });
}
