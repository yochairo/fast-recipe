import 'package:equatable/equatable.dart';

class SavedRecipeIngredient extends Equatable {
  const SavedRecipeIngredient({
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

class SavedRecipe extends Equatable {
  const SavedRecipe({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    this.ingredients = const [],
    this.instructions = const [],
    this.tips = const [],
    required this.recipeLanguage,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String description;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final List<SavedRecipeIngredient> ingredients;
  final List<String> instructions;
  final List<String> tips;
  final String recipeLanguage;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
        id,
        userId,
        title,
        description,
        difficulty,
        prepTimeMinutes,
        cookTimeMinutes,
        servings,
        ingredients,
        instructions,
        tips,
        recipeLanguage,
        createdAt,
      ];
}
