import 'package:crypto_currency/core/error/failures.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/domain/repositories/watchlist_repository.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_event.dart';
import 'package:crypto_currency/presentation/blocs/watchlist/watchlist_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WatchlistBloc extends Bloc<WatchlistEvent, WatchlistState> {
  WatchlistBloc({
    required WatchlistRepository watchlistRepository,
    required MarketRepository marketRepository,
  })  : _watchlistRepo = watchlistRepository,
        _marketRepo = marketRepository,
        super(const WatchlistState()) {
    on<WatchlistStarted>(_onStarted);
    on<WatchlistRefreshed>(_onRefreshed);
    on<WatchlistToggled>(_onToggled);
    on<WatchlistRemoved>(_onRemoved);
  }

  final WatchlistRepository _watchlistRepo;
  final MarketRepository _marketRepo;

  Future<void> _onStarted(
    WatchlistStarted event,
    Emitter<WatchlistState> emit,
  ) async {
    emit(state.copyWith(status: WatchlistStatus.loading));
    await _syncWatchlist(emit, forceRefresh: false);
  }

  Future<void> _onRefreshed(
    WatchlistRefreshed event,
    Emitter<WatchlistState> emit,
  ) async {
    await _syncWatchlist(emit, forceRefresh: true);
  }

  Future<void> _onToggled(
    WatchlistToggled event,
    Emitter<WatchlistState> emit,
  ) async {
    final normalized = event.coinId.toLowerCase();
    final updatedIds = state.isSaved(normalized)
        ? await _watchlistRepo.removeCoin(normalized)
        : await _watchlistRepo.addCoin(normalized);

    await _resolveCoinsForIds(emit, updatedIds.toSet(), forceRefresh: false);
  }

  Future<void> _onRemoved(
    WatchlistRemoved event,
    Emitter<WatchlistState> emit,
  ) async {
    final updatedIds = await _watchlistRepo.removeCoin(event.coinId);
    await _resolveCoinsForIds(emit, updatedIds.toSet(), forceRefresh: false);
  }

  Future<void> _syncWatchlist(
    Emitter<WatchlistState> emit, {
    required bool forceRefresh,
  }) async {
    try {
      final ids = await _watchlistRepo.getWatchlistIds();
      await _resolveCoinsForIds(emit, ids.toSet(), forceRefresh: forceRefresh);
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: WatchlistStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: WatchlistStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _resolveCoinsForIds(
    Emitter<WatchlistState> emit,
    Set<String> idSet, {
    required bool forceRefresh,
  }) async {
    if (idSet.isEmpty) {
      emit(
        state.copyWith(
          status: WatchlistStatus.empty,
          savedIds: const {},
          coins: const [],
          errorMessage: null,
        ),
      );
      return;
    }

    try {
      final coinsResult = await _marketRepo.getCoins(forceRefresh: forceRefresh);
      final matched = coinsResult.data
          .where((coin) => idSet.contains(coin.id.toLowerCase()))
          .toList(growable: false);

      emit(
        state.copyWith(
          status:
              matched.isEmpty ? WatchlistStatus.empty : WatchlistStatus.loaded,
          savedIds: idSet,
          coins: matched,
          errorMessage: null,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: WatchlistStatus.failure,
          savedIds: idSet,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
