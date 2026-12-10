import '../entities/recipe_generation_request.dart';
import '../entities/recipe_generation_result.dart';

abstract class ChatRepository {
  /// Generates a recipe from text prompt only.
  /// [sessionId] is empty on first call, then use the returned sessionId.
  Future<RecipeGenerationResult> generateFromText({
    required String prompt,
    required String sessionId,
    RecipeGenerationContext? context,
  });

  /// Generates a recipe from an image + text prompt (multipart form-data).
  /// [sessionId] is empty on first call, then use the returned sessionId.
  Future<RecipeGenerationResult> generateFromImage({
    required String prompt,
    required String imagePath,
    required String sessionId,
    RecipeGenerationContext? context,
  });

  /// Saves a generated recipe to the user's recipe collection and returns its id.
  Future<String> saveRecipe({
    required GeneratedRecipe recipe,
    required String languageCode,
  });
}
