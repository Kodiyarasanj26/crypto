import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:equatable/equatable.dart';

sealed class CoinDetailEvent extends Equatable {
  const CoinDetailEvent();

  @override
  List<Object?> get props => [];
}

final class CoinDetailRequested extends CoinDetailEvent {
  const CoinDetailRequested(this.coinId);

  final String coinId;

  @override
  List<Object?> get props => [coinId];
}

final class CoinChartTimeframeChanged extends CoinDetailEvent {
  const CoinChartTimeframeChanged(this.timeframe);

  final ChartTimeframe timeframe;

  @override
  List<Object?> get props => [timeframe];
}
