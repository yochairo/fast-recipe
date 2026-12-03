import '../entities/recipe_rating.dart';
import '../repositories/recipe_ratings_repository.dart';

class SaveRecipeToRatingsUseCase {
  const SaveRecipeToRatingsUseCase(this._repository);

  final RecipeRatingsRepository _repository;

  Future<RecipeRating> call({required String recipeId}) =>
      _repository.saveRecipeToRatings(recipeId: recipeId);
}
