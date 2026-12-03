import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_detail_entity.dart';
import 'package:equatable/equatable.dart';

enum CoinDetailStatus { initial, loading, loaded, failure }

class CoinDetailState extends Equatable {
  const CoinDetailState({
    this.status = CoinDetailStatus.initial,
    this.coin,
    this.chartPoints = const [],
    this.timeframe = ChartTimeframe.day7,
    this.isChartLoading = false,
    this.errorMessage,
  });

  final CoinDetailStatus status;
  final CoinDetailEntity? coin;
  final List<ChartPointEntity> chartPoints;
  final ChartTimeframe timeframe;
  final bool isChartLoading;
  final String? errorMessage;

  CoinDetailState copyWith({
    CoinDetailStatus? status,
    CoinDetailEntity? coin,
    List<ChartPointEntity>? chartPoints,
    ChartTimeframe? timeframe,
    bool? isChartLoading,
    String? errorMessage,
  }) {
    return CoinDetailState(
      status: status ?? this.status,
      coin: coin ?? this.coin,
      chartPoints: chartPoints ?? this.chartPoints,
      timeframe: timeframe ?? this.timeframe,
      isChartLoading: isChartLoading ?? this.isChartLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        coin,
        chartPoints,
        timeframe,
        isChartLoading,
        errorMessage,
      ];
}
