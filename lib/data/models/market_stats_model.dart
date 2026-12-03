import 'package:crypto_currency/domain/entities/market_stats_entity.dart';

class MarketStatsModel extends MarketStatsEntity {
  const MarketStatsModel({
    required super.totalMarketCapUsd,
    required super.totalVolume24hUsd,
    required super.marketCapChangePercentage24hUsd,
    required super.activeCryptocurrencies,
    required super.markets,
    required super.btcDominance,
    required super.ethDominance,
    required super.topGainers,
    required super.topLosers,
  });
}
