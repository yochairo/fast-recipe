import '../entities/recipe_rating.dart';

abstract class RecipeRatingsRepository {
  Future<List<RecipeRating>> getSavedRatings();

  Future<RecipeRating> saveRecipeToRatings({required String recipeId});

  Future<RecipeRating> rateRecipe({
    required String ratingId,
    required int rating,
    String? comment,
  });
}
