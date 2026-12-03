import '../entities/recipe_rating.dart';
import '../repositories/recipe_ratings_repository.dart';

class RateRecipeUseCase {
  const RateRecipeUseCase(this._repository);

  final RecipeRatingsRepository _repository;

  Future<RecipeRating> call({
    required String ratingId,
    required int rating,
    String? comment,
  }) => _repository.rateRecipe(
    ratingId: ratingId,
    rating: rating,
    comment: comment,
  );
}
