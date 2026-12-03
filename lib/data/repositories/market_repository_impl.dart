import 'package:crypto_currency/core/config/api_config.dart';
import 'package:crypto_currency/core/error/failures.dart';
import 'package:crypto_currency/data/datasources/market_remote_datasource.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_detail_entity.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:crypto_currency/domain/entities/market_stats_entity.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';

/// Coordinates public third-party API calls with in-memory TTL caching
/// (protecting against CoinGecko 429 rate limits) and deterministic local
/// search, filtering, and sorting.
class MarketRepositoryImpl implements MarketRepository {
  MarketRepositoryImpl({required MarketRemoteDataSource remoteDataSource})
      : _remote = remoteDataSource;

  final MarketRemoteDataSource _remote;

  _CacheEntry<List<CoinEntity>>? _coinsCache;
  _CacheEntry<MarketStatsEntity>? _statsCache;
  final Map<String, _CacheEntry<CoinDetailEntity>> _detailCache = {};
  final Map<String, _CacheEntry<List<ChartPointEntity>>> _chartCache = {};

  @override
  Future<MarketResult<List<CoinEntity>>> getCoins({
    MarketQuery query = const MarketQuery(),
    bool forceRefresh = false,
  }) async {
    final now = DateTime.now();
    final isFresh = !forceRefresh &&
        _coinsCache != null &&
        now.isBefore(_coinsCache!.expiresAt);

    if (isFresh) {
      return MarketResult<List<CoinEntity>>(
        data: applyQuery(_coinsCache!.value, query),
        source: DataSourceType.cache,
      );
    }

    try {
      final result = await _remote.fetchCoins();
      _coinsCache = _CacheEntry(
        value: result.data,
        expiresAt: now.add(ApiConfig.marketsCacheTtl),
      );
      return MarketResult<List<CoinEntity>>(
        data: applyQuery(result.data, query),
        source: result.source,
      );
    } on Failure catch (failure) {
      // Serve stale cached data on rate-limit if we already loaded markets once.
      if (failure.statusCode == 429 && _coinsCache != null) {
        return MarketResult<List<CoinEntity>>(
          data: applyQuery(_coinsCache!.value, query),
          source: DataSourceType.cache,
        );
      }
      rethrow;
    }
  }

  /// Pure helper exposed for unit testing search, filtering, and sorting.
  static List<CoinEntity> applyQuery(
    List<CoinEntity> coins,
    MarketQuery query,
  ) {
    var result = List<CoinEntity>.of(coins);

    final q = query.search.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result
          .where(
            (coin) =>
                coin.name.toLowerCase().contains(q) ||
                coin.symbol.toLowerCase().contains(q) ||
                coin.id.toLowerCase().contains(q),
          )
          .toList();
    }

    switch (query.filter) {
      case MarketFilter.all:
        break;
      case MarketFilter.top10:
        result = result
            .where((c) => c.marketCapRank > 0 && c.marketCapRank <= 10)
            .toList();
      case MarketFilter.gainers:
        result = result.where((c) => c.priceChangePercentage24h > 0).toList();
      case MarketFilter.losers:
        result = result.where((c) => c.priceChangePercentage24h < 0).toList();
    }

    final multiplier = query.sortOrder == SortOrder.ascending ? 1 : -1;
    result.sort((a, b) {
      final cmp = switch (query.sortBy) {
        MarketSortBy.rank => a.marketCapRank.compareTo(b.marketCapRank),
        MarketSortBy.price => a.currentPrice.compareTo(b.currentPrice),
        MarketSortBy.change24h =>
          a.priceChangePercentage24h.compareTo(b.priceChangePercentage24h),
        MarketSortBy.volume => a.totalVolume.compareTo(b.totalVolume),
        MarketSortBy.marketCap => a.marketCap.compareTo(b.marketCap),
      };
      return cmp * multiplier;
    });

    return List<CoinEntity>.unmodifiable(result);
  }

  @override
  Future<MarketResult<CoinDetailEntity>> getCoinDetail(String coinId) async {
    final now = DateTime.now();
    final cached = _detailCache[coinId];
    if (cached != null && now.isBefore(cached.expiresAt)) {
      return MarketResult(data: cached.value, source: DataSourceType.cache);
    }

    try {
      final result = await _remote.fetchCoinDetail(coinId);
      _detailCache[coinId] = _CacheEntry(
        value: result.data,
        expiresAt: now.add(ApiConfig.detailCacheTtl),
      );
      return result;
    } on Failure catch (failure) {
      if (failure.statusCode == 429 && cached != null) {
        return MarketResult(data: cached.value, source: DataSourceType.cache);
      }
      // Build detail fallback from already-loaded market list if CoinGecko throttles /coins/{id}.
      if (failure.statusCode == 429 && _coinsCache != null) {
        final match = _coinsCache!.value.cast<CoinEntity?>().firstWhere(
              (c) => c?.id == coinId,
              orElse: () => null,
            );
        if (match != null) {
          return MarketResult(
            data: CoinDetailEntity(
              id: match.id,
              symbol: match.symbol,
              name: match.name,
              image: match.image,
              currentPrice: match.currentPrice,
              marketCap: match.marketCap,
              marketCapRank: match.marketCapRank,
              totalVolume: match.totalVolume,
              high24h: match.high24h,
              low24h: match.low24h,
              priceChange24h: match.priceChange24h,
              priceChangePercentage24h: match.priceChangePercentage24h,
              circulatingSupply: match.circulatingSupply,
              totalSupply: match.totalSupply,
              maxSupply: match.maxSupply,
              ath: match.ath,
              atl: match.atl,
              sparklineIn7d: match.sparklineIn7d,
              description: '',
              homepage: '',
            ),
            source: DataSourceType.cache,
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<MarketResult<List<ChartPointEntity>>> getCoinChart(
    String coinId, {
    required ChartTimeframe timeframe,
  }) async {
    final key = '$coinId:${timeframe.days}';
    final now = DateTime.now();
    final cached = _chartCache[key];
    if (cached != null && now.isBefore(cached.expiresAt)) {
      return MarketResult(data: cached.value, source: DataSourceType.cache);
    }

    final symbol = _detailCache[coinId]?.value.symbol ??
        _coinsCache?.value
            .cast<CoinEntity?>()
            .firstWhere((c) => c?.id == coinId, orElse: () => null)
            ?.symbol;

    try {
      final result = await _remote.fetchCoinChart(
        coinId,
        timeframe: timeframe,
        symbol: symbol,
      );
      _chartCache[key] = _CacheEntry(
        value: result.data,
        expiresAt: now.add(ApiConfig.chartCacheTtl),
      );
      return result;
    } on Failure catch (failure) {
      if (failure.statusCode == 429 && cached != null) {
        return MarketResult(data: cached.value, source: DataSourceType.cache);
      }
      rethrow;
    }
  }

  @override
  Future<MarketResult<MarketStatsEntity>> getMarketStats() async {
    final now = DateTime.now();
    if (_statsCache != null && now.isBefore(_statsCache!.expiresAt)) {
      return MarketResult(
        data: _statsCache!.value,
        source: DataSourceType.cache,
      );
    }

    try {
      final result = await _remote.fetchMarketStats();
      _statsCache = _CacheEntry(
        value: result.data,
        expiresAt: now.add(ApiConfig.statsCacheTtl),
      );
      return result;
    } on Failure catch (failure) {
      if (failure.statusCode == 429 && _statsCache != null) {
        return MarketResult(
          data: _statsCache!.value,
          source: DataSourceType.cache,
        );
      }
      rethrow;
    }
  }
}

class _CacheEntry<T> {
  const _CacheEntry({required this.value, required this.expiresAt});

  final T value;
  final DateTime expiresAt;
}
