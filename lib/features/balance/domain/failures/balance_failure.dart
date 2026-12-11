import 'package:equatable/equatable.dart';

class BalanceFailure extends Equatable implements Exception {
  const BalanceFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => 'BalanceFailure: $message';
}
