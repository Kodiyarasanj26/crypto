import 'package:crypto_currency/domain/entities/coin_entity.dart';

/// Extended domain entity for the Coin Detail screen.
class CoinDetailEntity extends CoinEntity {
  const CoinDetailEntity({
    required super.id,
    required super.symbol,
    required super.name,
    required super.image,
    required super.currentPrice,
    required super.marketCap,
    required super.marketCapRank,
    required super.totalVolume,
    required super.high24h,
    required super.low24h,
    required super.priceChange24h,
    required super.priceChangePercentage24h,
    required super.circulatingSupply,
    required super.totalSupply,
    required super.maxSupply,
    required super.ath,
    required super.atl,
    required super.sparklineIn7d,
    required this.description,
    required this.homepage,
  });

  final String description;
  final String homepage;

  @override
  List<Object?> get props => [...super.props, description, homepage];
}
