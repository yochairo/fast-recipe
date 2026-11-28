import '../entities/recipe_generation_result.dart';
import '../repositories/chat_repository.dart';

class SaveRecipeUseCase {
  const SaveRecipeUseCase(this._repository);

  final ChatRepository _repository;

  Future<void> call({
    required GeneratedRecipe recipe,
    required String languageCode,
  }) =>
      _repository.saveRecipe(
        recipe: recipe,
        languageCode: languageCode,
      );
}
