import 'package:equatable/equatable.dart';

sealed class WatchlistEvent extends Equatable {
  const WatchlistEvent();

  @override
  List<Object?> get props => [];
}

final class WatchlistStarted extends WatchlistEvent {
  const WatchlistStarted();
}

final class WatchlistRefreshed extends WatchlistEvent {
  const WatchlistRefreshed();
}

final class WatchlistToggled extends WatchlistEvent {
  const WatchlistToggled(this.coinId);

  final String coinId;

  @override
  List<Object?> get props => [coinId];
}

final class WatchlistRemoved extends WatchlistEvent {
  const WatchlistRemoved(this.coinId);

  final String coinId;

  @override
  List<Object?> get props => [coinId];
}
