import '../../domain/entities/saved_recipe.dart';

class SavedRecipeModel extends SavedRecipe {
  const SavedRecipeModel({
    required super.id,
    required super.userId,
    required super.title,
    required super.description,
    required super.difficulty,
    required super.prepTimeMinutes,
    required super.cookTimeMinutes,
    required super.servings,
    super.ingredients,
    super.instructions,
    super.tips,
    required super.recipeLanguage,
    required super.createdAt,
  });

  factory SavedRecipeModel.fromRemote(Map<String, dynamic> map) {
    final recipeJson = map['recipes'] is Map<String, dynamic>
        ? map['recipes'] as Map<String, dynamic>
        : const <String, dynamic>{};

    final rawIngredients = recipeJson['ingredients'] ?? map['ingredients'];
    final ingredients = <SavedRecipeIngredient>[];
    if (rawIngredients is List) {
      for (final item in rawIngredients) {
        if (item is Map<String, dynamic>) {
          ingredients.add(
            SavedRecipeIngredient(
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

    final parsedDate =
        DateTime.tryParse((map['created_at'] ?? '').toString())?.toLocal() ??
            DateTime.now();

    return SavedRecipeModel(
      id: (map['id'] ?? '').toString(),
      userId: (map['user_id'] ?? '').toString(),
      title: (recipeJson['title'] ?? map['title'] ?? '').toString(),
      description: (recipeJson['description'] ?? '').toString(),
      difficulty: (recipeJson['difficulty'] ?? '').toString(),
      prepTimeMinutes: (recipeJson['prep_time_minutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (recipeJson['cook_time_minutes'] as num?)?.toInt() ?? 0,
      servings: (recipeJson['servings'] as num?)?.toInt() ?? 1,
      ingredients: ingredients,
      instructions: instructions,
      tips: tips,
      recipeLanguage: (map['recipe_language'] ?? 'es').toString(),
      createdAt: parsedDate,
    );
  }
}
