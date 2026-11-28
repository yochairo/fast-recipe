import 'package:equatable/equatable.dart';

class ChatFailure extends Equatable implements Exception {
  const ChatFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => 'ChatFailure: $message';
}
