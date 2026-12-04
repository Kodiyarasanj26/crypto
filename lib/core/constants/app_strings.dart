/// Centralized UI strings, labels, messages, and route/tab titles.
abstract final class AppStrings {
  static const String appName = 'CryptoPulse';

  // Navigation Tabs
  static const String tabMarkets = 'Markets';
  static const String tabStats = 'Stats';
  static const String tabWatchlist = 'Watchlist';

  // Markets Screen
  static const String marketsTitle = 'Crypto Markets';
  static const String searchHint = 'Search coins (e.g. BTC, Solana)...';
  static const String filterAll = 'All';
  static const String filterTop10 = 'Top 10';
  static const String filterGainers = 'Gainers';
  static const String filterLosers = 'Losers';
  static const String sortLabel = 'Sort';
  static const String sortRank = 'Market Cap Rank';
  static const String sortPrice = 'Price';
  static const String sortChange24h = '24h Change';
  static const String sortVolume = '24h Volume';
  static const String sortMarketCap = 'Market Cap';
  static const String ascending = 'Low to High';
  static const String descending = 'High to Low';
  static const String resetFilters = 'Reset Filters';

  // Coin Detail Screen
  static const String marketStatsSection = 'Market Statistics';
  static const String range24hSection = '24h Price Range';
  static const String chartLineMode = 'Area';
  static const String chartCandleMode = 'Candles';
  static const String supplySection = 'Supply Breakdown';
  static const String aboutSection = 'About';
  static const String marketCap = 'Market Cap';
  static const String volume24h = '24h Volume';
  static const String high24h = '24h High';
  static const String low24h = '24h Low';
  static const String allTimeHigh = 'All-Time High';
  static const String allTimeLow = 'All-Time Low';
  static const String circulatingSupply = 'Circulating Supply';
  static const String totalSupply = 'Total Supply';
  static const String maxSupply = 'Max Supply';
  static const String unlimited = 'Unlimited (∞)';
  static const String notAvailable = 'N/A';
  static const String addedToWatchlist = 'Added to watchlist';
  static const String removedFromWatchlist = 'Removed from watchlist';

  // Market Statistics Screen
  static const String statsTitle = 'Market Statistics';
  static const String globalMarketCap = 'Global Market Cap';
  static const String globalVolume24h = '24h Global Volume';
  static const String activeCoins = 'Active Coins';
  static const String activeMarkets = 'Exchanges / Markets';
  static const String dominanceTitle = 'Market Dominance';
  static const String btcDominance = 'BTC';
  static const String ethDominance = 'ETH';
  static const String othersDominance = 'Others';
  static const String topGainers = 'Top Gainers (24h)';
  static const String topLosers = 'Top Losers (24h)';

  // Watchlist Screen
  static const String watchlistTitle = 'Watchlist';
  static const String emptyWatchlistTitle = 'Your watchlist is empty';
  static const String emptyWatchlistSubtitle =
      'Star coins from Markets or Coin Details to track their live price and performance here.';
  static const String browseMarkets = 'Browse Markets';

  // Empty & Error States
  static const String emptySearchTitle = 'No matching coins found';
  static const String emptySearchSubtitle =
      'Try adjusting your search query or clearing active filters.';
  static const String errorTitle = 'Unable to load market data';
  static const String retry = 'Retry';
  static const String noDescription =
      'Detailed project overview is currently unavailable for this asset.';
  static const String dataSourceLive = 'Live';
  static const String dataSourceCache = 'Cached';

  // API Key Vault (Secure Storage)
  static const String apiKeyVaultTitle = 'Binance API Key Vault';
  static const String apiKeyVaultDescription =
      'Stored in hardware-backed encrypted storage (Android Keystore / iOS Keychain). Never logged or committed.';
  static const String apiKeyInputHint = 'Paste Binance API key';
  static const String apiKeySavedStatus = 'Configured in encrypted storage';
  static const String apiKeyNotSetStatus = 'Not set (using public endpoints)';
  static const String saveKey = 'Save Securely';
  static const String removeKey = 'Delete Key';
  static const String close = 'Close';
  static const String apiKeySavedMessage = 'Binance API key encrypted & saved';
  static const String apiKeyRemovedMessage = 'Binance API key removed';

  // Coin Compare & Research Signals
  static const String compareTitle = 'Compare Assets';
  static const String compareSubtitle = 'Normalized % performance & research metrics';
  static const String selectCoinHint = 'Select coin';
  static const String vsLabel = 'VS';
  static const String liquidityRatio = 'Vol / MCap';
  static const String fromAth = 'From ATH';
}
