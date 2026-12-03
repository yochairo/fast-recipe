import '../../domain/entities/recipe_rating.dart';

class RecipeRatingModel extends RecipeRating {
  const RecipeRatingModel({
    required super.id,
    required super.recipeId,
    required super.userId,
    super.rating,
    super.comment,
    required super.createdAt,
    required super.recipeTitle,
    required super.recipeDescription,
    required super.difficulty,
    required super.prepTimeMinutes,
    required super.cookTimeMinutes,
    required super.servings,
    super.ingredients,
    super.instructions,
    super.tips,
    required super.recipeLanguage,
    required super.recipeCreatedAt,
  });

  factory RecipeRatingModel.fromRemote(Map<String, dynamic> map) {
    final recipeRow = map['recipes'] is Map<String, dynamic>
        ? map['recipes'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final recipeJson = recipeRow['recipes'] is Map<String, dynamic>
        ? recipeRow['recipes'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawIngredients =
        recipeJson['ingredients'] ?? recipeRow['ingredients'];
    final ingredients = <RecipeRatingIngredient>[];
    if (rawIngredients is List) {
      for (final item in rawIngredients) {
        if (item is Map<String, dynamic>) {
          ingredients.add(
            RecipeRatingIngredient(
              name: (item['name'] ?? '').toString(),
              amount: (item['amount'] ?? '').toString(),
              notes: item['notes']?.toString(),
            ),
          );
        }
      }
    }

    final rawInstructions = recipeJson['instructions'];
    final instructions = rawInstructions is List
        ? rawInstructions.map((e) => e.toString()).toList()
        : const <String>[];

    final rawTips = recipeJson['tips'];
    final tips = rawTips is List
        ? rawTips.map((e) => e.toString()).toList()
        : const <String>[];

    final parsedCreatedAt =
        DateTime.tryParse((map['created_at'] ?? '').toString())?.toLocal() ??
        DateTime.now();

    final parsedRecipeCreatedAt =
        DateTime.tryParse(
          (recipeRow['created_at'] ?? '').toString(),
        )?.toLocal() ??
        parsedCreatedAt;

    return RecipeRatingModel(
      id: (map['id'] ?? '').toString(),
      recipeId: (map['recipe_id'] ?? '').toString(),
      userId: (map['user_id'] ?? '').toString(),
      rating: (map['rating'] as num?)?.toInt(),
      comment: map['comment']?.toString(),
      createdAt: parsedCreatedAt,
      recipeTitle: (recipeJson['title'] ?? recipeRow['title'] ?? '').toString(),
      recipeDescription: (recipeJson['description'] ?? '').toString(),
      difficulty: (recipeJson['difficulty'] ?? '').toString(),
      prepTimeMinutes: (recipeJson['prep_time_minutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (recipeJson['cook_time_minutes'] as num?)?.toInt() ?? 0,
      servings: (recipeJson['servings'] as num?)?.toInt() ?? 1,
      ingredients: ingredients,
      instructions: instructions,
      tips: tips,
      recipeLanguage: (recipeRow['recipe_language'] ?? 'es').toString(),
      recipeCreatedAt: parsedRecipeCreatedAt,
    );
  }
}
