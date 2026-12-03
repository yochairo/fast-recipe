import 'package:equatable/equatable.dart';

class RecipeRatingIngredient extends Equatable {
  const RecipeRatingIngredient({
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

class RecipeRating extends Equatable {
  const RecipeRating({
    required this.id,
    required this.recipeId,
    required this.userId,
    this.rating,
    this.comment,
    required this.createdAt,
    required this.recipeTitle,
    required this.recipeDescription,
    required this.difficulty,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    this.ingredients = const [],
    this.instructions = const [],
    this.tips = const [],
    required this.recipeLanguage,
    required this.recipeCreatedAt,
  });

  final String id;
  final String recipeId;
  final String userId;
  final int? rating;
  final String? comment;
  final DateTime createdAt;
  final String recipeTitle;
  final String recipeDescription;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final List<RecipeRatingIngredient> ingredients;
  final List<String> instructions;
  final List<String> tips;
  final String recipeLanguage;
  final DateTime recipeCreatedAt;

  bool get isRated => rating != null;

  RecipeRating copyWith({
    int? rating,
    String? comment,
  }) {
    return RecipeRating(
      id: id,
      recipeId: recipeId,
      userId: userId,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      createdAt: createdAt,
      recipeTitle: recipeTitle,
      recipeDescription: recipeDescription,
      difficulty: difficulty,
      prepTimeMinutes: prepTimeMinutes,
      cookTimeMinutes: cookTimeMinutes,
      servings: servings,
      ingredients: ingredients,
      instructions: instructions,
      tips: tips,
      recipeLanguage: recipeLanguage,
      recipeCreatedAt: recipeCreatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    recipeId,
    userId,
    rating,
    comment,
    createdAt,
    recipeTitle,
    recipeDescription,
    difficulty,
    prepTimeMinutes,
    cookTimeMinutes,
    servings,
    ingredients,
    instructions,
    tips,
    recipeLanguage,
    recipeCreatedAt,
  ];
}
