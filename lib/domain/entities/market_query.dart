import 'package:equatable/equatable.dart';

enum MarketFilter { all, top10, gainers, losers }

enum MarketSortBy { rank, price, change24h, volume, marketCap }

enum SortOrder { ascending, descending }

/// Encapsulates search, filter, and sort state for the Markets list.
class MarketQuery extends Equatable {
  const MarketQuery({
    this.search = '',
    this.filter = MarketFilter.all,
    this.sortBy = MarketSortBy.rank,
    this.sortOrder = SortOrder.ascending,
  });

  final String search;
  final MarketFilter filter;
  final MarketSortBy sortBy;
  final SortOrder sortOrder;

  bool get hasActiveFilters =>
      search.trim().isNotEmpty ||
      filter != MarketFilter.all ||
      sortBy != MarketSortBy.rank ||
      sortOrder != SortOrder.ascending;

  MarketQuery copyWith({
    String? search,
    MarketFilter? filter,
    MarketSortBy? sortBy,
    SortOrder? sortOrder,
  }) {
    return MarketQuery(
      search: search ?? this.search,
      filter: filter ?? this.filter,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [search, filter, sortBy, sortOrder];
}
