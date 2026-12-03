import 'package:crypto_currency/domain/entities/market_query.dart';
import 'package:equatable/equatable.dart';

sealed class MarketsEvent extends Equatable {
  const MarketsEvent();

  @override
  List<Object?> get props => [];
}

final class MarketsStarted extends MarketsEvent {
  const MarketsStarted();
}

final class MarketsRefreshed extends MarketsEvent {
  const MarketsRefreshed();
}

final class MarketsSearchChanged extends MarketsEvent {
  const MarketsSearchChanged(this.search);

  final String search;

  @override
  List<Object?> get props => [search];
}

final class MarketsFilterChanged extends MarketsEvent {
  const MarketsFilterChanged(this.filter);

  final MarketFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class MarketsSortChanged extends MarketsEvent {
  const MarketsSortChanged({
    required this.sortBy,
    required this.sortOrder,
  });

  final MarketSortBy sortBy;
  final SortOrder sortOrder;

  @override
  List<Object?> get props => [sortBy, sortOrder];
}

final class MarketsFiltersReset extends MarketsEvent {
  const MarketsFiltersReset();
}
