import 'package:equatable/equatable.dart';

/// Single timestamped price point for interactive charts.
class ChartPointEntity extends Equatable {
  const ChartPointEntity({
    required this.timestampMs,
    required this.price,
  });

  final int timestampMs;
  final double price;

  @override
  List<Object?> get props => [timestampMs, price];
}

enum ChartTimeframe {
  day1(label: '1D', days: 1),
  day7(label: '7D', days: 7),
  day30(label: '1M', days: 30),
  day90(label: '3M', days: 90),
  day365(label: '1Y', days: 365);

  const ChartTimeframe({required this.label, required this.days});

  final String label;
  final int days;
}
