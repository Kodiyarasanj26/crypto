import 'package:crypto_currency/core/network/binance_api_key_interceptor.dart';
import 'package:crypto_currency/core/security/secure_key_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

class _TestRequestHandler extends RequestInterceptorHandler {
  RequestOptions? forwardedOptions;

  @override
  void next(RequestOptions requestOptions) {
    forwardedOptions = requestOptions;
  }
}

void main() {
  late MockFlutterSecureStorage mockStorage;
  late FlutterSecureKeyStorageImpl keyStorage;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    keyStorage = FlutterSecureKeyStorageImpl(storage: mockStorage);
  });

  group('FlutterSecureKeyStorageImpl', () {
    test('saves, reads, and deletes Binance API key in encrypted storage',
        () async {
      when(
        () => mockStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      ).thenAnswer((_) async {});
      when(() => mockStorage.read(key: any(named: 'key')))
          .thenAnswer((_) async => 'sample-api-key-123456');
      when(() => mockStorage.delete(key: any(named: 'key')))
          .thenAnswer((_) async {});

      await keyStorage.saveBinanceApiKey('  sample-api-key-123456  ');
      verify(
        () => mockStorage.write(
          key: 'binance_api_key_v1',
          value: 'sample-api-key-123456',
        ),
      ).called(1);

      final loaded = await keyStorage.getBinanceApiKey();
      expect(loaded, 'sample-api-key-123456');
      expect(await keyStorage.hasBinanceApiKey(), isTrue);

      await keyStorage.deleteBinanceApiKey();
      verify(() => mockStorage.delete(key: 'binance_api_key_v1')).called(1);
    });

    test('masks API keys safely for UI display', () {
      expect(
        FlutterSecureKeyStorageImpl.maskKey('1234567890abcdef'),
        '1234••••••••cdef',
      );
      expect(FlutterSecureKeyStorageImpl.maskKey('short'), '••••••••');
    });
  });

  group('BinanceApiKeyInterceptor', () {
    test('attaches X-MBX-APIKEY only to verified Binance hosts', () async {
      when(() => mockStorage.read(key: any(named: 'key')))
          .thenAnswer((_) async => 'secret-binance-key');

      final interceptor = BinanceApiKeyInterceptor(keyStorage: keyStorage);

      final binanceOptions = RequestOptions(
        baseUrl: 'https://api.binance.com/api/v3',
        path: '/ticker/24hr',
      );
      final binanceHandler = _TestRequestHandler();
      await interceptor.onRequest(binanceOptions, binanceHandler);
      expect(
        binanceHandler.forwardedOptions?.headers['X-MBX-APIKEY'],
        'secret-binance-key',
      );

      final coinGeckoOptions = RequestOptions(
        baseUrl: 'https://api.coingecko.com/api/v3',
        path: '/coins/markets',
      );
      final cgHandler = _TestRequestHandler();
      await interceptor.onRequest(coinGeckoOptions, cgHandler);
      expect(
        cgHandler.forwardedOptions?.headers.containsKey('X-MBX-APIKEY'),
        isFalse,
      );
    });
  });
}
