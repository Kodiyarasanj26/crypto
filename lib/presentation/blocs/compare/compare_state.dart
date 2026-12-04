import 'package:crypto_currency/domain/entities/chart_point_entity.dart';
import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:equatable/equatable.dart';

class CompareState extends Equatable {
  const CompareState({
    this.coinA,
    this.coinB,
    this.timeframe = ChartTimeframe.day7,
    this.seriesA = const [],
    this.seriesB = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final CoinEntity? coinA;
  final CoinEntity? coinB;
  final ChartTimeframe timeframe;
  final List<ChartPointEntity> seriesA;
  final List<ChartPointEntity> seriesB;
  final bool isLoading;
  final String? errorMessage;

  double get returnPercentA => _periodReturn(seriesA);
  double get returnPercentB => _periodReturn(seriesB);

  static double _periodReturn(List<ChartPointEntity> points) {
    if (points.length < 2 || points.first.price <= 0) return 0.0;
    return ((points.last.price - points.first.price) / points.first.price) *
        100;
  }

  /// Normalizes a price series to percentage return from its initial point.
  static List<double> normalizeReturns(List<ChartPointEntity> points) {
    if (points.isEmpty || points.first.price <= 0) return const [];
    final base = points.first.price;
    return points
        .map((p) => ((p.price - base) / base) * 100)
        .toList(growable: false);
  }

  CompareState copyWith({
    CoinEntity? coinA,
    CoinEntity? coinB,
    ChartTimeframe? timeframe,
    List<ChartPointEntity>? seriesA,
    List<ChartPointEntity>? seriesB,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CompareState(
      coinA: coinA ?? this.coinA,
      coinB: coinB ?? this.coinB,
      timeframe: timeframe ?? this.timeframe,
      seriesA: seriesA ?? this.seriesA,
      seriesB: seriesB ?? this.seriesB,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        coinA,
        coinB,
        timeframe,
        seriesA,
        seriesB,
        isLoading,
        errorMessage,
      ];
}
