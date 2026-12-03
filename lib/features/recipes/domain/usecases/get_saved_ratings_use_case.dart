import '../entities/recipe_rating.dart';
import '../repositories/recipe_ratings_repository.dart';

class GetSavedRatingsUseCase {
  const GetSavedRatingsUseCase(this._repository);

  final RecipeRatingsRepository _repository;

  Future<List<RecipeRating>> call() => _repository.getSavedRatings();
}
