import 'package:crypto_currency/core/error/failures.dart';
import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:crypto_currency/presentation/blocs/compare/compare_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CompareCubit extends Cubit<CompareState> {
  CompareCubit({required MarketRepository marketRepository})
      : _repository = marketRepository,
        super(const CompareState());

  final MarketRepository _repository;

  Future<void> initialize({
    required List<CoinEntity> availableCoins,
    CoinEntity? initialCoinA,
  }) async {
    if (availableCoins.isEmpty) return;
    final coinA = initialCoinA ?? availableCoins.first;
    final coinB = availableCoins.firstWhere(
      (c) => c.id != coinA.id,
      orElse: () => coinA,
    );
    emit(state.copyWith(coinA: coinA, coinB: coinB));
    await _loadCharts();
  }

  Future<void> selectCoinA(CoinEntity coin) async {
    emit(state.copyWith(coinA: coin));
    await _loadCharts();
  }

  Future<void> selectCoinB(CoinEntity coin) async {
    emit(state.copyWith(coinB: coin));
    await _loadCharts();
  }

  Future<void> swapCoins() async {
    if (state.coinA == null || state.coinB == null) return;
    emit(
      state.copyWith(
        coinA: state.coinB,
        coinB: state.coinA,
        seriesA: state.seriesB,
        seriesB: state.seriesA,
      ),
    );
  }

  Future<void> changeTimeframe(ChartTimeframe timeframe) async {
    if (timeframe == state.timeframe) return;
    emit(state.copyWith(timeframe: timeframe));
    await _loadCharts();
  }

  Future<void> retry() => _loadCharts();

  Future<void> _loadCharts() async {
    final a = state.coinA;
    final b = state.coinB;
    if (a == null || b == null) return;

    emit(state.copyWith(isLoading: true, errorMessage: null));
    try {
      final results = await Future.wait([
        _repository.getCoinChart(a.id, timeframe: state.timeframe),
        _repository.getCoinChart(b.id, timeframe: state.timeframe),
      ]);
      emit(
        state.copyWith(
          seriesA: results[0].data,
          seriesB: results[1].data,
          isLoading: false,
          errorMessage: null,
        ),
      );
    } on Failure catch (failure) {
      emit(state.copyWith(isLoading: false, errorMessage: failure.message));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: e.toString()));
    }
  }
}
