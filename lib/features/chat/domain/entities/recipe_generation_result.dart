import 'package:equatable/equatable.dart';

class RecipeIngredient extends Equatable {
  const RecipeIngredient({
    required this.name,
    required this.amount,
    this.notes,
  });

  final String name;
  final String amount;
  final String? notes;

  @override
  List<Object?> get props => [name, amount, notes];
}

class GeneratedRecipe extends Equatable {
  const GeneratedRecipe({
    required this.title,
    required this.description,
    required this.difficulty,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    this.ingredients = const [],
    this.instructions = const [],
    this.tips = const [],
  });

  final String title;
  final String description;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final List<RecipeIngredient> ingredients;
  final List<String> instructions;
  final List<String> tips;

  @override
  List<Object?> get props => [
        title,
        description,
        difficulty,
        prepTimeMinutes,
        cookTimeMinutes,
        servings,
        ingredients,
        instructions,
        tips,
      ];
}

class RecipeGenerationResult extends Equatable {
  const RecipeGenerationResult({
    required this.sessionId,
    required this.turnCount,
    required this.remainingTurns,
    this.exceptions = '',
    this.detectedIngredients = const [],
    this.recipe,
    this.notes = '',
  });

  final String sessionId;
  final int turnCount;
  final int remainingTurns;
  final String exceptions;
  final List<String> detectedIngredients;
  final GeneratedRecipe? recipe;
  final String notes;

  @override
  List<Object?> get props => [
        sessionId,
        turnCount,
        remainingTurns,
        exceptions,
        detectedIngredients,
        recipe,
        notes,
      ];
}
