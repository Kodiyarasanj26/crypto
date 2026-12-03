import 'package:crypto_currency/core/error/failures.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/presentation/blocs/coin_detail/coin_detail_event.dart';
import 'package:crypto_currency/presentation/blocs/coin_detail/coin_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoinDetailBloc extends Bloc<CoinDetailEvent, CoinDetailState> {
  CoinDetailBloc({required MarketRepository marketRepository})
      : _repository = marketRepository,
        super(const CoinDetailState()) {
    on<CoinDetailRequested>(_onRequested);
    on<CoinChartTimeframeChanged>(_onTimeframeChanged);
  }

  final MarketRepository _repository;

  Future<void> _onRequested(
    CoinDetailRequested event,
    Emitter<CoinDetailState> emit,
  ) async {
    emit(state.copyWith(status: CoinDetailStatus.loading, errorMessage: null));
    try {
      final detailFuture = _repository.getCoinDetail(event.coinId);
      final chartFuture = _repository.getCoinChart(
        event.coinId,
        timeframe: state.timeframe,
      );

      final detailResult = await detailFuture;
      final chartResult = await chartFuture;

      emit(
        state.copyWith(
          status: CoinDetailStatus.loaded,
          coin: detailResult.data,
          chartPoints: chartResult.data,
          isChartLoading: false,
          errorMessage: null,
        ),
      );
    } on Failure catch (failure) {
      emit(
        state.copyWith(
          status: CoinDetailStatus.failure,
          errorMessage: failure.message,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: CoinDetailStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onTimeframeChanged(
    CoinChartTimeframeChanged event,
    Emitter<CoinDetailState> emit,
  ) async {
    final coinId = state.coin?.id;
    if (coinId == null) return;

    emit(
      state.copyWith(
        timeframe: event.timeframe,
        isChartLoading: true,
      ),
    );
    try {
      final chartResult = await _repository.getCoinChart(
        coinId,
        timeframe: event.timeframe,
      );
      emit(
        state.copyWith(
          chartPoints: chartResult.data,
          isChartLoading: false,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isChartLoading: false));
    }
  }
}
