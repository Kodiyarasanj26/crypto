import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/core/di/injection_container.dart';
import 'package:crypto_currency/core/theme/app_theme.dart';
import 'package:crypto_currency/presentation/blocs/market_stats/market_stats_bloc.dart';
import 'package:crypto_currency/presentation/blocs/market_stats/market_stats_event.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_bloc.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_event.dart';
import 'package:crypto_currency/presentation/blocs/theme/theme_cubit.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_bloc.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_event.dart';
import 'package:crypto_currency/presentation/screens/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const CryptoPulseApp());
}

class CryptoPulseApp extends StatelessWidget {
  const CryptoPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
        BlocProvider<MarketsBloc>(
          create: (_) => sl<MarketsBloc>()..add(const MarketsStarted()),
        ),
        BlocProvider<MarketStatsBloc>(
          create: (_) =>
              sl<MarketStatsBloc>()..add(const MarketStatsRequested()),
        ),
        BlocProvider<WatchlistBloc>(
          create: (_) => sl<WatchlistBloc>()..add(const WatchlistStarted()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const HomeShell(),
          );
        },
      ),
    );
  }
}
