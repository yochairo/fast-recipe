import '../entities/recipe_generation_request.dart';
import '../entities/recipe_generation_result.dart';
import '../repositories/chat_repository.dart';

class GenerateRecipeFromTextUseCase {
  const GenerateRecipeFromTextUseCase(this._repository);

  final ChatRepository _repository;

  Future<RecipeGenerationResult> call({
    required String prompt,
    required String sessionId,
    RecipeGenerationContext? context,
  }) => _repository.generateFromText(
    prompt: prompt,
    sessionId: sessionId,
    context: context,
  );
}

class GenerateRecipeFromImageUseCase {
  const GenerateRecipeFromImageUseCase(this._repository);

  final ChatRepository _repository;

  Future<RecipeGenerationResult> call({
    required String prompt,
    required String imagePath,
    required String sessionId,
    RecipeGenerationContext? context,
  }) => _repository.generateFromImage(
    prompt: prompt,
    imagePath: imagePath,
    sessionId: sessionId,
    context: context,
  );
}
