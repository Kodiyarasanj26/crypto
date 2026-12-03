import 'package:equatable/equatable.dart';

sealed class MarketStatsEvent extends Equatable {
  const MarketStatsEvent();

  @override
  List<Object?> get props => [];
}

final class MarketStatsRequested extends MarketStatsEvent {
  const MarketStatsRequested();
}
