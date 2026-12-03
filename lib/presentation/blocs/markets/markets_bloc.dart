import 'package:crypto_currency/core/error/failures.dart';
import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_event.dart';
import 'package:crypto_currency/presentation/blocs/markets/markets_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MarketsBloc extends Bloc<MarketsEvent, MarketsState> {
  MarketsBloc({required MarketRepository marketRepository})
      : _repository = marketRepository,
        super(const MarketsState()) {
    on<MarketsStarted>(_onStarted);
    on<MarketsRefreshed>(_onRefreshed);
    on<MarketsSearchChanged>(_onSearchChanged);
    on<MarketsFilterChanged>(_onFilterChanged);
    on<MarketsSortChanged>(_onSortChanged);
    on<MarketsFiltersReset>(_onFiltersReset);
  }

  final MarketRepository _repository;

  Future<void> _onStarted(
    MarketsStarted event,
    Emitter<MarketsState> emit,
  ) async {
    emit(state.copyWith(status: MarketsStatus.loading));
    await _loadCoins(emit, query: state.query, forceRefresh: false);
  }

  Future<void> _onRefreshed(
    MarketsRefreshed event,
    Emitter<MarketsState> emit,
  ) async {
    if (state.coins.isEmpty) {
      emit(state.copyWith(status: MarketsStatus.loading));
    }
    await _loadCoins(emit, query: state.query, forceRefresh: true);
  }

  Future<void> _onSearchChanged(
    MarketsSearchChanged event,
    Emitter<MarketsState> emit,
  ) async {
    final nextQuery = state.query.copyWith(search: event.search);
    await _loadCoins(emit, query: nextQuery, forceRefresh: false);
  }

  Future<void> _onFilterChanged(
    MarketsFilterChanged event,
    Emitter<MarketsState> emit,
  ) async {
    final nextQuery = state.query.copyWith(filter: event.filter);
    await _loadCoins(emit, query: nextQuery, forceRefresh: false);
  }

  Future<void> _onSortChanged(
    MarketsSortChanged event,
    Emitter<MarketsState> emit,
  ) async {
    final nextQuery = state.query.copyWith(
      sortBy: event.sortBy,
      sortOrder: event.sortOrder,
    );
    await _loadCoins(emit, query: nextQuery, forceRefresh: false);
  }

  Future<void> _onFiltersReset(
    MarketsFiltersReset event,
    Emitter<MarketsState> emit,
  ) async {
    await _loadCoins(emit, query: const MarketQuery(), forceRefresh: false);
  }

  Future<void> _loadCoins(
    Emitter<MarketsState> emit, {
    required MarketQuery query,
    required bool forceRefresh,
  }) async {
    try {
      final result = await _repository.getCoins(
        query: query,
        forceRefresh: forceRefresh,
      );
      emit(
        state.copyWith(
          status:
              result.data.isEmpty ? MarketsStatus.empty : MarketsStatus.loaded,
          coins: result.data,
          query: query,
          dataSource: result.source,
          errorMessage: null,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: MarketsStatus.failure,
          query: query,
          errorMessage: failure.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MarketsStatus.failure,
          query: query,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
