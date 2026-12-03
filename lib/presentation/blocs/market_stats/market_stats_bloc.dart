import 'package:crypto_currency/core/error/failures.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/presentation/blocs/market_stats/market_stats_event.dart';
import 'package:crypto_currency/presentation/blocs/market_stats/market_stats_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MarketStatsBloc extends Bloc<MarketStatsEvent, MarketStatsState> {
  MarketStatsBloc({required MarketRepository marketRepository})
      : _repository = marketRepository,
        super(const MarketStatsState()) {
    on<MarketStatsRequested>(_onRequested);
  }

  final MarketRepository _repository;

  Future<void> _onRequested(
    MarketStatsRequested event,
    Emitter<MarketStatsState> emit,
  ) async {
    if (state.stats == null) {
      emit(state.copyWith(status: MarketStatsStatus.loading));
    }
    try {
      final result = await _repository.getMarketStats();
      emit(
        state.copyWith(
          status: MarketStatsStatus.loaded,
          stats: result.data,
          dataSource: result.source,
          errorMessage: null,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: MarketStatsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: MarketStatsStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
