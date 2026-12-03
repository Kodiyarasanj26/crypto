/// Public third-party REST API configuration (no custom backend required).
abstract final class ApiConfig {
  static const String coinGeckoBaseUrl = 'https://api.coingecko.com/api/v3';
  static const String binanceApiBaseUrl = 'https://api.binance.com/api/v3';
  static const String binancePublicBaseUrl =
      'https://data-api.binance.vision/api/v3';

  static const Duration connectTimeout = Duration(seconds: 8);
  static const Duration receiveTimeout = Duration(seconds: 12);

  // Client-side TTLs to protect against CoinGecko free-tier rate limits (429).
  static const Duration marketsCacheTtl = Duration(seconds: 60);
  static const Duration detailCacheTtl = Duration(seconds: 120);
  static const Duration chartCacheTtl = Duration(seconds: 120);
  static const Duration statsCacheTtl = Duration(seconds: 60);
}
