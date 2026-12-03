import 'package:crypto_currency/domain/entities/coin_entity.dart';
import 'package:equatable/equatable.dart';

enum WatchlistStatus { initial, loading, loaded, empty, failure }

class WatchlistState extends Equatable {
  const WatchlistState({
    this.status = WatchlistStatus.initial,
    this.savedIds = const {},
    this.coins = const [],
    this.errorMessage,
  });

  final WatchlistStatus status;
  final Set<String> savedIds;
  final List<CoinEntity> coins;
  final String? errorMessage;

  bool isSaved(String coinId) => savedIds.contains(coinId.toLowerCase());

  WatchlistState copyWith({
    WatchlistStatus? status,
    Set<String>? savedIds,
    List<CoinEntity>? coins,
    String? errorMessage,
  }) {
    return WatchlistState(
      status: status ?? this.status,
      savedIds: savedIds ?? this.savedIds,
      coins: coins ?? this.coins,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, savedIds, coins, errorMessage];
}
