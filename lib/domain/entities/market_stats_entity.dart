import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:equatable/equatable.dart';

/// Global market overview and top movers for the Market Statistics screen.
class MarketStatsEntity extends Equatable {
  const MarketStatsEntity({
    required this.totalMarketCapUsd,
    required this.totalVolume24hUsd,
    required this.marketCapChangePercentage24hUsd,
    required this.activeCryptocurrencies,
    required this.markets,
    required this.btcDominance,
    required this.ethDominance,
    required this.topGainers,
    required this.topLosers,
  });

  final double totalMarketCapUsd;
  final double totalVolume24hUsd;
  final double marketCapChangePercentage24hUsd;
  final int activeCryptocurrencies;
  final int markets;
  final double btcDominance;
  final double ethDominance;
  final List<CoinEntity> topGainers;
  final List<CoinEntity> topLosers;

  double get othersDominance =>
      (100.0 - btcDominance - ethDominance).clamp(0.0, 100.0);

  @override
  List<Object?> get props => [
        totalMarketCapUsd,
        totalVolume24hUsd,
        marketCapChangePercentage24hUsd,
        activeCryptocurrencies,
        markets,
        btcDominance,
        ethDominance,
        topGainers,
        topLosers,
      ];
}
