import 'package:equatable/equatable.dart';

class RecipesFailure extends Equatable implements Exception {
  const RecipesFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() => 'RecipesFailure: $message';
}
