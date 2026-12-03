import 'package:crypto_currency/data/datasources/watchlist_local_datasource.dart';
import 'package:crypto_currency/domain/repositories/watchlist_repository.dart';

/// Persists watchlist coin IDs locally on the device via [WatchlistLocalDataSource].
class WatchlistRepositoryImpl implements WatchlistRepository {
  WatchlistRepositoryImpl({required WatchlistLocalDataSource localDataSource})
      : _local = localDataSource;

  final WatchlistLocalDataSource _local;

  @override
  Future<List<String>> getWatchlistIds() => _local.getIds();

  @override
  Future<List<String>> addCoin(String coinId) async {
    final normalized = coinId.trim().toLowerCase();
    final current = List<String>.of(await _local.getIds());
    if (!current.contains(normalized)) {
      current.add(normalized);
      await _local.saveIds(current);
    }
    return List<String>.unmodifiable(current);
  }

  @override
  Future<List<String>> removeCoin(String coinId) async {
    final normalized = coinId.trim().toLowerCase();
    final current = List<String>.of(await _local.getIds())
      ..removeWhere((id) => id == normalized);
    await _local.saveIds(current);
    return List<String>.unmodifiable(current);
  }
}
