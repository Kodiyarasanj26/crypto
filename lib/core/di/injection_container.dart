import 'package:crypto_currency/core/config/api_config.dart';
import 'package:crypto_currency/core/network/binance_api_key_interceptor.dart';
import 'package:crypto_currency/core/network/dio_client.dart';
import 'package:crypto_currency/core/security/secure_key_storage.dart';
import 'package:crypto_currency/data/datasources/market_remote_datasource.dart';
import 'package:crypto_currency/data/datasources/watchlist_local_datasource.dart';
import 'package:crypto_currency/data/repositories/market_repository_impl.dart';
import 'package:crypto_currency/data/repositories/watchlist_repository_impl.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/domain/repositories/watchlist_repository.dart';
import 'package:crypto_currency/presentation/blocs/coin_detail/coin_detail_bloc.dart';
import 'package:crypto_currency/presentation/blocs/compare/compare_cubit.dart';
import 'package:crypto_currency/presentation/blocs/market_stats/market_stats_bloc.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_bloc.dart';
import 'package:crypto_currency/presentation/blocs/theme/theme_cubit.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt sl = GetIt.instance;

/// Initializes service locator dependencies for the application.
Future<void> initDependencies() async {
  if (sl.isRegistered<MarketRepository>()) return;

  final prefs = await SharedPreferences.getInstance();

  // Security & Storage
  final secureKeyStorage = FlutterSecureKeyStorageImpl();
  await secureKeyStorage.seedFromEnvironmentIfPresent();

  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerSingleton<SecureKeyStorage>(secureKeyStorage);

  // Network Clients
  sl.registerLazySingleton<DioClient>(
    () => DioClient(baseUrl: ApiConfig.coinGeckoBaseUrl),
    instanceName: 'coinGecko',
  );
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      baseUrl: ApiConfig.binancePublicBaseUrl,
      interceptors: [
        BinanceApiKeyInterceptor(keyStorage: sl<SecureKeyStorage>()),
      ],
    ),
    instanceName: 'binance',
  );
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      baseUrl: ApiConfig.binanceApiBaseUrl,
      interceptors: [
        BinanceApiKeyInterceptor(keyStorage: sl<SecureKeyStorage>()),
      ],
    ),
    instanceName: 'binanceAuth',
  );

  // Data Sources
  sl.registerLazySingleton<MarketRemoteDataSource>(
    () => MarketRemoteDataSourceImpl(
      coinGeckoClient: sl<DioClient>(instanceName: 'coinGecko'),
      binancePublicClient: sl<DioClient>(instanceName: 'binance'),
      binanceAuthClient: sl<DioClient>(instanceName: 'binanceAuth'),
      keyStorage: sl<SecureKeyStorage>(),
    ),
  );
  sl.registerLazySingleton<WatchlistLocalDataSource>(
    () => WatchlistLocalDataSourceImpl(sl<SharedPreferences>()),
  );

  // Repositories
  sl.registerLazySingleton<MarketRepository>(
    () => MarketRepositoryImpl(remoteDataSource: sl<MarketRemoteDataSource>()),
  );
  sl.registerLazySingleton<WatchlistRepository>(
    () => WatchlistRepositoryImpl(
      localDataSource: sl<WatchlistLocalDataSource>(),
    ),
  );

  // BLoCs / Cubits (Presentation ViewModels)
  sl.registerFactory<MarketsBloc>(
    () => MarketsBloc(marketRepository: sl<MarketRepository>()),
  );
  sl.registerFactory<MarketStatsBloc>(
    () => MarketStatsBloc(marketRepository: sl<MarketRepository>()),
  );
  sl.registerFactory<WatchlistBloc>(
    () => WatchlistBloc(
      watchlistRepository: sl<WatchlistRepository>(),
      marketRepository: sl<MarketRepository>(),
    ),
  );
  sl.registerFactory<CoinDetailBloc>(
    () => CoinDetailBloc(marketRepository: sl<MarketRepository>()),
  );
  sl.registerFactory<CompareCubit>(
    () => CompareCubit(marketRepository: sl<MarketRepository>()),
  );
  sl.registerLazySingleton<ThemeCubit>(() => ThemeCubit());
}
