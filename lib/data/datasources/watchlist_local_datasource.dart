import 'package:shared_preferences/shared_preferences.dart';

abstract interface class WatchlistLocalDataSource {
  Future<List<String>> getIds();
  Future<void> saveIds(List<String> ids);
}

class WatchlistLocalDataSourceImpl implements WatchlistLocalDataSource {
  WatchlistLocalDataSourceImpl(this._prefs);

  static const String _watchlistKey = 'crypto_pulse_watchlist_ids';
  final SharedPreferences _prefs;

  @override
  Future<List<String>> getIds() async {
    return _prefs.getStringList(_watchlistKey) ?? const [];
  }

  @override
  Future<void> saveIds(List<String> ids) async {
    await _prefs.setStringList(_watchlistKey, ids);
  }
}
