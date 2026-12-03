import 'package:equatable/equatable.dart';

/// Core domain entity representing a cryptocurrency in market lists.
class CoinEntity extends Equatable {
  const CoinEntity({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.currentPrice,
    required this.marketCap,
    required this.marketCapRank,
    required this.totalVolume,
    required this.high24h,
    required this.low24h,
    required this.priceChange24h,
    required this.priceChangePercentage24h,
    required this.circulatingSupply,
    required this.totalSupply,
    required this.maxSupply,
    required this.ath,
    required this.atl,
    required this.sparklineIn7d,
  });

  final String id;
  final String symbol;
  final String name;
  final String image;
  final double currentPrice;
  final double marketCap;
  final int marketCapRank;
  final double totalVolume;
  final double high24h;
  final double low24h;
  final double priceChange24h;
  final double priceChangePercentage24h;
  final double circulatingSupply;
  final double? totalSupply;
  final double? maxSupply;
  final double ath;
  final double atl;
  final List<double> sparklineIn7d;

  bool get isPositive24h => priceChangePercentage24h >= 0;

  double? get supplyProgress {
    final cap = maxSupply ?? totalSupply;
    if (cap == null || cap <= 0) return null;
    return (circulatingSupply / cap).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
        id,
        symbol,
        name,
        image,
        currentPrice,
        marketCap,
        marketCapRank,
        totalVolume,
        high24h,
        low24h,
        priceChange24h,
        priceChangePercentage24h,
        circulatingSupply,
        totalSupply,
        maxSupply,
        ath,
        atl,
        sparklineIn7d,
      ];
}
