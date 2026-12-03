import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:crypto_currency/domain/repositories/market_repository.dart';
import 'package:equatable/equatable.dart';

enum MarketsStatus { initial, loading, loaded, empty, failure }

class MarketsState extends Equatable {
  const MarketsState({
    this.status = MarketsStatus.initial,
    this.coins = const [],
    this.query = const MarketQuery(),
    this.dataSource = DataSourceType.live,
    this.errorMessage,
  });

  final MarketsStatus status;
  final List<CoinEntity> coins;
  final MarketQuery query;
  final DataSourceType dataSource;
  final String? errorMessage;

  MarketsState copyWith({
    MarketsStatus? status,
    List<CoinEntity>? coins,
    MarketQuery? query,
    DataSourceType? dataSource,
    String? errorMessage,
  }) {
    return MarketsState(
      status: status ?? this.status,
      coins: coins ?? this.coins,
      query: query ?? this.query,
      dataSource: dataSource ?? this.dataSource,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, coins, query, dataSource, errorMessage];
}
