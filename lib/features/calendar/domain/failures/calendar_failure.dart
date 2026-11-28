import 'package:equatable/equatable.dart';

class CalendarFailure extends Equatable implements Exception {
  const CalendarFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => 'CalendarFailure: $message';
}
