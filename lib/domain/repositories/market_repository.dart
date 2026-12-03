import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_detail_entity.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:crypto_currency/domain/entities/market_stats_entity.dart';

/// Represents the origin of fetched market data for transparency in UI.
enum DataSourceType { live, cache }

class MarketResult<T> {
  const MarketResult({
    required this.data,
    required this.source,
  });

  final T data;
  final DataSourceType source;
}

/// Abstract contract for market research data operations.
abstract interface class MarketRepository {
  Future<MarketResult<List<CoinEntity>>> getCoins({
    MarketQuery query = const MarketQuery(),
    bool forceRefresh = false,
  });

  Future<MarketResult<CoinDetailEntity>> getCoinDetail(String coinId);

  Future<MarketResult<List<ChartPointEntity>>> getCoinChart(
    String coinId, {
    required ChartTimeframe timeframe,
  });

  Future<MarketResult<MarketStatsEntity>> getMarketStats();
}
