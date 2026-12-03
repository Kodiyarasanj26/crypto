import 'package:crypto_currency/domain/entities/coin_entity.dart';

/// Data transfer model mapping CoinGecko `/coins/markets` JSON to [CoinEntity].
class CoinModel extends CoinEntity {
  const CoinModel({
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
  });

  factory CoinModel.fromJson(Map<String, dynamic> json) {
    final rawSparkline = json['sparkline_in_7d'] is Map
        ? (json['sparkline_in_7d'] as Map)['price']
        : null;

    return CoinModel(
      id: (json['id'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      image: (json['image'] ?? '').toString(),
      currentPrice: _toDouble(json['current_price']),
      marketCap: _toDouble(json['market_cap']),
      marketCapRank: _toInt(json['market_cap_rank']),
      totalVolume: _toDouble(json['total_volume']),
      high24h: _toDouble(json['high_24h']),
      low24h: _toDouble(json['low_24h']),
      priceChange24h: _toDouble(json['price_change_24h']),
      priceChangePercentage24h: _toDouble(json['price_change_percentage_24h']),
      circulatingSupply: _toDouble(json['circulating_supply']),
      totalSupply: _toNullableDouble(json['total_supply']),
      maxSupply: _toNullableDouble(json['max_supply']),
      ath: _toDouble(json['ath']),
      atl: _toDouble(json['atl']),
      sparklineIn7d: rawSparkline is List
          ? rawSparkline.map(_toDouble).toList(growable: false)
          : const [],
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static double? _toNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }
}
