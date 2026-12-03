import 'package:crypto_currency/domain/entities/market_stats_entity.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:equatable/equatable.dart';

enum MarketStatsStatus { initial, loading, loaded, failure }

class MarketStatsState extends Equatable {
  const MarketStatsState({
    this.status = MarketStatsStatus.initial,
    this.stats,
    this.dataSource = DataSourceType.live,
    this.errorMessage,
  });

  final MarketStatsStatus status;
  final MarketStatsEntity? stats;
  final DataSourceType dataSource;
  final String? errorMessage;

  MarketStatsState copyWith({
    MarketStatsStatus? status,
    MarketStatsEntity? stats,
    DataSourceType? dataSource,
    String? errorMessage,
  }) {
    return MarketStatsState(
      status: status ?? this.status,
      stats: stats ?? this.stats,
      dataSource: dataSource ?? this.dataSource,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, stats, dataSource, errorMessage];
}
