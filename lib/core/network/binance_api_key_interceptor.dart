import 'package:crypto_currency/core/security/secure_key_storage.dart';
import 'package:dio/dio.dart';

/// Injects the stored Binance API key (`X-MBX-APIKEY`) exclusively for
/// verified Binance API hosts, preventing accidental credential leakage.
class BinanceApiKeyInterceptor extends Interceptor {
  BinanceApiKeyInterceptor({required SecureKeyStorage keyStorage})
      : _keyStorage = keyStorage;

  static const Set<String> _allowedHosts = {
    'api.binance.com',
    'data-api.binance.vision',
  };

  final SecureKeyStorage _keyStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final host = options.uri.host.toLowerCase();
    if (_allowedHosts.contains(host)) {
      final apiKey = await _keyStorage.getBinanceApiKey();
      if (apiKey != null && apiKey.isNotEmpty) {
        options.headers['X-MBX-APIKEY'] = apiKey;
      }
    }
    super.onRequest(options, handler);
  }
}
