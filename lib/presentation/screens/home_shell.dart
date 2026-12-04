import 'package:crypto_currency/core/constants/app_strings.dart';
import 'package:crypto_currency/presentation/blocs/theme/theme_cubit.dart';
import 'package:crypto_currency/presentation/screens/compare_coins_screen.dart';
import 'package:crypto_currency/presentation/screens/market_stats_screen.dart';
import 'package:crypto_currency/presentation/screens/markets_screen.dart';
import 'package:crypto_currency/presentation/screens/watchlist_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Top-level bottom-navigation shell preserving tab state via [IndexedStack].
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titles = const [
      AppStrings.marketsTitle,
      AppStrings.statsTitle,
      AppStrings.watchlistTitle,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_currentIndex]),
        actions: [
          IconButton(
            onPressed: () => CompareCoinsScreen.open(context),
            tooltip: AppStrings.compareTitle,
            icon: const Icon(Icons.compare_arrows_rounded),
          ),
          // IconButton(
          //   onPressed: () => ApiKeyVaultDialog.show(context),
          //   tooltip: AppStrings.apiKeyVaultTitle,
          //   icon: const Icon(Icons.vpn_key_outlined),
          // ),
          IconButton(
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
            icon: Icon(
              isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const MarketsScreen(),
          const MarketStatsScreen(),
          WatchlistScreen(onBrowseMarkets: () => _switchTab(0)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _switchTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.candlestick_chart_outlined),
            selectedIcon: Icon(Icons.candlestick_chart_rounded),
            label: AppStrings.tabMarkets,
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: Icon(Icons.pie_chart_rounded),
            label: AppStrings.tabStats,
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline_rounded),
            selectedIcon: Icon(Icons.star_rounded),
            label: AppStrings.tabWatchlist,
          ),
        ],
      ),
    );
  }
}
