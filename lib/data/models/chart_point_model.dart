import 'package:crypto_currency/domain/entities/chart_point_entity.dart';

class ChartPointModel extends ChartPointEntity {
  const ChartPointModel({
    required super.timestampMs,
    required super.price,
  });

  factory ChartPointModel.fromCoinGeckoPair(List<dynamic> pair) {
    return ChartPointModel(
      timestampMs: (pair[0] as num).toInt(),
      price: (pair[1] as num).toDouble(),
    );
  }
}
