import 'package:crypto_currency/domain/entities/coin_detail_entity.dart';

class CoinDetailModel extends CoinDetailEntity {
  const CoinDetailModel({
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
    required super.description,
    required super.homepage,
  });

  factory CoinDetailModel.fromCoinGeckoJson(Map<String, dynamic> json) {
    final md = (json['market_data'] as Map<String, dynamic>?) ?? const {};
    final descMap = (json['description'] as Map<String, dynamic>?) ?? const {};
    final linksMap = (json['links'] as Map<String, dynamic>?) ?? const {};
    final imageMap = (json['image'] as Map<String, dynamic>?) ?? const {};
    final sparklineMap =
        (md['sparkline_7d'] as Map<String, dynamic>?) ?? const {};
    final homepages = linksMap['homepage'];

    String cleanDescription = (descMap['en'] ?? '').toString();
    cleanDescription = cleanDescription
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return CoinDetailModel(
      id: (json['id'] ?? '').toString(),
      symbol: (json['symbol'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      image: (imageMap['large'] ?? imageMap['small'] ?? '').toString(),
      currentPrice: _nestedUsd(md['current_price']),
      marketCap: _nestedUsd(md['market_cap']),
      marketCapRank: _toInt(json['market_cap_rank']),
      totalVolume: _nestedUsd(md['total_volume']),
      high24h: _nestedUsd(md['high_24h']),
      low24h: _nestedUsd(md['low_24h']),
      priceChange24h: _toDouble(md['price_change_24h']),
      priceChangePercentage24h: _toDouble(md['price_change_percentage_24h']),
      circulatingSupply: _toDouble(md['circulating_supply']),
      totalSupply: _toNullableDouble(md['total_supply']),
      maxSupply: _toNullableDouble(md['max_supply']),
      ath: _nestedUsd(md['ath']),
      atl: _nestedUsd(md['atl']),
      sparklineIn7d: sparklineMap['price'] is List
          ? (sparklineMap['price'] as List).map(_toDouble).toList()
          : const [],
      description: cleanDescription,
      homepage: homepages is List
          ? homepages
              .map((e) => e.toString())
              .firstWhere((e) => e.isNotEmpty, orElse: () => '')
          : '',
    );
  }

  static double _nestedUsd(dynamic map) {
    if (map is Map) return _toDouble(map['usd']);
    return 0.0;
  }

  static double _toDouble(dynamic v) =>
      v is num ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0.0;

  static double? _toNullableDouble(dynamic v) =>
      v == null ? null : (v is num ? v.toDouble() : double.tryParse('$v'));

  static int _toInt(dynamic v) =>
      v is num ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0;
}
