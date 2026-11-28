import '../../domain/entities/recipe_generation_result.dart';

class RecipeGenerationResultModel extends RecipeGenerationResult {
  const RecipeGenerationResultModel({
    required super.sessionId,
    required super.turnCount,
    required super.remainingTurns,
    super.exceptions,
    super.detectedIngredients,
    super.recipe,
    super.notes,
  });

  factory RecipeGenerationResultModel.fromRemote(Map<String, dynamic> map) {
    final rawRecipes = map['recipes'];
    GeneratedRecipe? recipe;

    if (rawRecipes != null && rawRecipes is Map<String, dynamic>) {
      recipe = _parseRecipe(rawRecipes);
    }

    final rawIngredients = map['detected_ingredients'];
    final detectedIngredients = rawIngredients is List
        ? rawIngredients.map((e) => e.toString()).toList()
        : const <String>[];

    final rawExceptions = map['exceptions']?.toString().trim() ?? '';
    final exceptions = rawExceptions.toLowerCase() == 'null'
        ? ''
        : rawExceptions;
    final rawNotes = map['notes']?.toString().trim() ?? '';
    final notes = rawNotes.toLowerCase() == 'null' ? '' : rawNotes;

    return RecipeGenerationResultModel(
      sessionId: (map['session_id'] ?? '').toString(),
      turnCount: (map['turn_count'] as num?)?.toInt() ?? 1,
      remainingTurns: (map['remaining_turns'] as num?)?.toInt() ?? 0,
      exceptions: exceptions,
      detectedIngredients: detectedIngredients,
      recipe: recipe,
      notes: notes,
    );
  }

  static GeneratedRecipe _parseRecipe(Map<String, dynamic> map) {
    final rawIngredients = map['ingredients'];
    final ingredients = <RecipeIngredient>[];
    if (rawIngredients is List) {
      for (final item in rawIngredients) {
        if (item is Map<String, dynamic>) {
          ingredients.add(
            RecipeIngredient(
              name: (item['name'] ?? '').toString(),
              amount: (item['amount'] ?? '').toString(),
              notes: item['notes']?.toString(),
            ),
          );
        }
      }
    }

    final rawInstructions = map['instructions'];
    final instructions = rawInstructions is List
        ? rawInstructions.map((e) => e.toString()).toList()
        : const <String>[];

    final rawTips = map['tips'];
    final tips = rawTips is List
        ? rawTips.map((e) => e.toString()).toList()
        : const <String>[];

    return GeneratedRecipe(
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      difficulty: (map['difficulty'] ?? '').toString(),
      prepTimeMinutes: (map['prep_time_minutes'] as num?)?.toInt() ?? 0,
      cookTimeMinutes: (map['cook_time_minutes'] as num?)?.toInt() ?? 0,
      servings: (map['servings'] as num?)?.toInt() ?? 1,
      ingredients: ingredients,
      instructions: instructions,
      tips: tips,
    );
  }

  static List<Map<String, dynamic>> ingredientsToRemoteList(
    List<RecipeIngredient> ingredients,
  ) {
    return ingredients
        .map(
          (ing) => <String, dynamic>{
            'name': ing.name,
            'amount': ing.amount,
            if (ing.notes != null && ing.notes!.isNotEmpty) 'notes': ing.notes,
          },
        )
        .toList();
  }

  static Map<String, dynamic> recipeToRemoteMap(GeneratedRecipe recipe) {
    return <String, dynamic>{
      'title': recipe.title,
      'description': recipe.description,
      'difficulty': recipe.difficulty,
      'prep_time_minutes': recipe.prepTimeMinutes,
      'cook_time_minutes': recipe.cookTimeMinutes,
      'servings': recipe.servings,
      'ingredients': ingredientsToRemoteList(recipe.ingredients),
      'instructions': recipe.instructions,
      'tips': recipe.tips,
    };
  }
}
