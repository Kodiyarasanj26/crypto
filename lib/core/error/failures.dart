import 'package:equatable/equatable.dart';

/// Base failure type returned across repository and domain boundaries.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Unable to connect. Please check your network connection.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}

final class ServerFailure extends Failure {
  const ServerFailure([
    super.message = 'Server error occurred while loading market data.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}
