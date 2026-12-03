import 'package:crypto_currency/core/config/api_config.dart';
import 'package:crypto_currency/core/error/failures.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Configured Dio wrapper with timeouts, redacting logging interceptor,
/// optional request interceptors, and consistent [DioException] -> [Failure] mapping.
class DioClient {
  DioClient({
    String? baseUrl,
    Dio? dio,
    List<Interceptor> interceptors = const [],
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl ?? ApiConfig.coinGeckoBaseUrl,
                connectTimeout: ApiConfig.connectTimeout,
                receiveTimeout: ApiConfig.receiveTimeout,
                headers: const {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ) {
    if (dio == null) {
      _dio.interceptors.addAll(interceptors);
      _dio.interceptors.add(_AppLoggingInterceptor());
    }
  }

  final Dio _dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Failure _mapDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkFailure('Request timed out. Please retry.', statusCode);
      case DioExceptionType.connectionError:
        return NetworkFailure(
          'Cannot reach server. Check your connection.',
          statusCode,
        );
      case DioExceptionType.badResponse:
        if (statusCode == 429) {
          return ServerFailure(
            'Rate limit reached. Please try again shortly.',
            statusCode,
          );
        }
        return ServerFailure(
          'Server returned status $statusCode.',
          statusCode,
        );
      case DioExceptionType.cancel:
        return const NetworkFailure('Request was cancelled.');
      default:
        return NetworkFailure(error.message ?? 'Unexpected network error.');
    }
  }
}

class _AppLoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      final hasApiKey = options.headers.containsKey('X-MBX-APIKEY');
      debugPrint(
        '[DIO] -> ${options.method} ${options.uri}'
        '${hasApiKey ? ' [X-MBX-APIKEY: REDACTED]' : ''}',
      );
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint(
        '[DIO] !! ${err.requestOptions.uri} (${err.response?.statusCode}): ${err.message}',
      );
    }
    super.onError(err, handler);
  }
}
