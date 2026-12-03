import 'package:crypto_currency/core/config/api_config.dart';
import 'package:crypto_currency/core/error/failures.dart';
import 'package:crypto_currency/core/network/dio_client.dart';
import 'package:crypto_currency/core/security/secure_key_storage.dart';
import 'package:crypto_currency/data/models/chart_point_model.dart';
import 'package:crypto_currency/data/models/coin_detail_model.dart';
import 'package:crypto_currency/data/models/coin_model.dart';
import 'package:crypto_currency/data/models/market_stats_model.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:dio/dio.dart';

abstract interface class MarketRemoteDataSource {
  Future<MarketResult<List<CoinModel>>> fetchCoins();
  Future<MarketResult<CoinDetailModel>> fetchCoinDetail(String coinId);
  Future<MarketResult<List<ChartPointModel>>> fetchCoinChart(
    String coinId, {
    required ChartTimeframe timeframe,
    String? symbol,
  });
  Future<MarketResult<MarketStatsModel>> fetchMarketStats();
}

/// Integrates directly with public third-party REST APIs:
/// - CoinGecko Public API (`https://api.coingecko.com/api/v3`) for market cap,
///   supply, metadata, global stats, and chart data.
/// - Binance API (`https://api.binance.com/api/v3` with hardware-secured
///   `X-MBX-APIKEY` when configured, or `https://data-api.binance.vision/api/v3`)
///   for live ticker enrichment and rate-limit chart fallback.
class MarketRemoteDataSourceImpl implements MarketRemoteDataSource {
  MarketRemoteDataSourceImpl({
    required DioClient coinGeckoClient,
    DioClient? binancePublicClient,
    DioClient? binanceAuthClient,
    SecureKeyStorage? keyStorage,
  })  : _coinGecko = coinGeckoClient,
        _binancePublic = binancePublicClient ??
            DioClient(baseUrl: ApiConfig.binancePublicBaseUrl),
        _binanceAuth = binanceAuthClient ??
            DioClient(baseUrl: ApiConfig.binanceApiBaseUrl),
        _keyStorage = keyStorage;

  final DioClient _coinGecko;
  final DioClient _binancePublic;
  final DioClient _binanceAuth;
  final SecureKeyStorage? _keyStorage;

  Future<DioClient> _selectBinanceClient() async {
    final hasKey = await (_keyStorage?.hasBinanceApiKey() ?? Future.value(false));
    return hasKey ? _binanceAuth : _binancePublic;
  }

  @override
  Future<MarketResult<List<CoinModel>>> fetchCoins() async {
    final response = await _coinGecko.get(
      '/coins/markets',
      queryParameters: const {
        'vs_currency': 'usd',
        'order': 'market_cap_desc',
        'per_page': 50,
        'page': 1,
        'sparkline': true,
        'price_change_percentage': '24h',
      },
    );

    final rawList = response.data is List ? response.data as List : const [];
    final coins = rawList
        .whereType<Map<String, dynamic>>()
        .map(CoinModel.fromJson)
        .toList(growable: false);

    final enriched = await _enrichPricesFromBinance(coins);
    return MarketResult(data: enriched, source: DataSourceType.live);
  }

  /// Best-effort live price & 24h ticker enrichment from Binance Spot API.
  Future<List<CoinModel>> _enrichPricesFromBinance(List<CoinModel> coins) async {
    if (coins.isEmpty) return coins;
    try {
      final client = await _selectBinanceClient();
      Response<dynamic> response;
      try {
        response = await client.get('/ticker/24hr');
      } on Failure {
        // Fallback to public data-api mirror if api.binance.com is geo-blocked (451).
        if (client == _binanceAuth) {
          response = await _binancePublic.get('/ticker/24hr');
        } else {
          rethrow;
        }
      }

      if (response.data is! List) return coins;
      final tickerMap = <String, Map<String, dynamic>>{};
      for (final item in response.data as List) {
        if (item is Map<String, dynamic>) {
          final pair = item['symbol']?.toString();
          if (pair != null && pair.endsWith('USDT')) {
            tickerMap[pair] = item;
          }
        }
      }

      return coins.map((coin) {
        final sym = coin.symbol.toUpperCase();
        if (sym == 'USDT' || sym == 'USDC') return coin;
        final ticker = tickerMap['${sym}USDT'];
        if (ticker == null) return coin;

        final lastPrice = double.tryParse('${ticker['lastPrice']}');
        final changePct = double.tryParse('${ticker['priceChangePercent']}');
        final high = double.tryParse('${ticker['highPrice']}');
        final low = double.tryParse('${ticker['lowPrice']}');

        if (lastPrice == null || lastPrice <= 0) return coin;
        return CoinModel(
          id: coin.id,
          symbol: coin.symbol,
          name: coin.name,
          image: coin.image,
          currentPrice: lastPrice,
          marketCap: coin.marketCap,
          marketCapRank: coin.marketCapRank,
          totalVolume: coin.totalVolume,
          high24h: (high != null && high > 0) ? high : coin.high24h,
          low24h: (low != null && low > 0) ? low : coin.low24h,
          priceChange24h: coin.priceChange24h,
          priceChangePercentage24h: changePct ?? coin.priceChangePercentage24h,
          circulatingSupply: coin.circulatingSupply,
          totalSupply: coin.totalSupply,
          maxSupply: coin.maxSupply,
          ath: coin.ath,
          atl: coin.atl,
          sparklineIn7d: coin.sparklineIn7d,
        );
      }).toList(growable: false);
    } catch (_) {
      return coins;
    }
  }

  @override
  Future<MarketResult<CoinDetailModel>> fetchCoinDetail(String coinId) async {
    final response = await _coinGecko.get(
      '/coins/$coinId',
      queryParameters: const {
        'localization': false,
        'tickers': false,
        'market_data': true,
        'community_data': false,
        'developer_data': false,
        'sparkline': true,
      },
    );

    final dataMap = _asMap(response.data);
    return MarketResult(
      data: CoinDetailModel.fromCoinGeckoJson(dataMap),
      source: DataSourceType.live,
    );
  }

  @override
  Future<MarketResult<List<ChartPointModel>>> fetchCoinChart(
    String coinId, {
    required ChartTimeframe timeframe,
    String? symbol,
  }) async {
    try {
      final response = await _coinGecko.get(
        '/coins/$coinId/market_chart',
        queryParameters: {'vs_currency': 'usd', 'days': timeframe.days},
      );
      final body = _asMap(response.data);
      final rawPrices = (body['prices'] as List?) ?? const [];
      final points = rawPrices
          .whereType<List<dynamic>>()
          .where((pair) => pair.length >= 2)
          .map(ChartPointModel.fromCoinGeckoPair)
          .toList(growable: false);

      return MarketResult(data: points, source: DataSourceType.live);
    } on Failure catch (failure) {
      final canTryBinance = symbol != null &&
          symbol.isNotEmpty &&
          symbol.toLowerCase() != 'usdt' &&
          symbol.toLowerCase() != 'usdc';
      if (failure.statusCode == 429 && canTryBinance) {
        return _fetchBinanceChart(symbol: symbol, timeframe: timeframe);
      }
      rethrow;
    }
  }

  Future<MarketResult<List<ChartPointModel>>> _fetchBinanceChart({
    required String symbol,
    required ChartTimeframe timeframe,
  }) async {
    final (interval, limit) = switch (timeframe) {
      ChartTimeframe.day1 => ('30m', 48),
      ChartTimeframe.day7 => ('4h', 42),
      ChartTimeframe.day30 => ('1d', 30),
      ChartTimeframe.day90 => ('1d', 90),
      ChartTimeframe.day365 => ('1w', 52),
    };

    final client = await _selectBinanceClient();
    final query = {
      'symbol': '${symbol.toUpperCase()}USDT',
      'interval': interval,
      'limit': limit,
    };

    Response<dynamic> response;
    try {
      response = await client.get('/klines', queryParameters: query);
    } on Failure {
      if (client == _binanceAuth) {
        response = await _binancePublic.get('/klines', queryParameters: query);
      } else {
        rethrow;
      }
    }

    final rawList = response.data is List ? response.data as List : const [];
    final points = rawList
        .whereType<List<dynamic>>()
        .where((kline) => kline.length >= 5)
        .map(
          (kline) => ChartPointModel(
            timestampMs: (kline[0] as num).toInt(),
            price: double.tryParse(kline[4].toString()) ?? 0.0,
          ),
        )
        .toList(growable: false);

    return MarketResult(data: points, source: DataSourceType.live);
  }

  @override
  Future<MarketResult<MarketStatsModel>> fetchMarketStats() async {
    final results = await Future.wait<dynamic>([
      _coinGecko.get('/global'),
      fetchCoins(),
    ]);

    final globalResponse = results[0] as Response<dynamic>;
    final coinsResult = results[1] as MarketResult<List<CoinModel>>;

    final globalBody = _asMap(_asMap(globalResponse.data)['data']);
    final totalCapMap = _asMap(globalBody['total_market_cap']);
    final totalVolMap = _asMap(globalBody['total_volume']);
    final dominanceMap = _asMap(globalBody['market_cap_percentage']);

    final sortedDesc = [...coinsResult.data]..sort(
        (a, b) =>
            b.priceChangePercentage24h.compareTo(a.priceChangePercentage24h),
      );
    final sortedAsc = [...coinsResult.data]..sort(
        (a, b) =>
            a.priceChangePercentage24h.compareTo(b.priceChangePercentage24h),
      );

    return MarketResult(
      data: MarketStatsModel(
        totalMarketCapUsd: _toDouble(totalCapMap['usd']),
        totalVolume24hUsd: _toDouble(totalVolMap['usd']),
        marketCapChangePercentage24hUsd:
            _toDouble(globalBody['market_cap_change_percentage_24h_usd']),
        activeCryptocurrencies:
            (globalBody['active_cryptocurrencies'] as num?)?.toInt() ?? 0,
        markets: (globalBody['markets'] as num?)?.toInt() ?? 0,
        btcDominance: _toDouble(dominanceMap['btc']),
        ethDominance: _toDouble(dominanceMap['eth']),
        topGainers: sortedDesc.take(5).toList(growable: false),
        topLosers: sortedAsc.take(5).toList(growable: false),
      ),
      source: DataSourceType.live,
    );
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return const {};
  }

  double _toDouble(dynamic value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0.0;
}
