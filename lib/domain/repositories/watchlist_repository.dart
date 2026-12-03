/// Abstract contract for managing user watchlist coin IDs.
abstract interface class WatchlistRepository {
  Future<List<String>> getWatchlistIds();

  Future<List<String>> addCoin(String coinId);

  Future<List<String>> removeCoin(String coinId);
}
