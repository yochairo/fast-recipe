import '../entities/saved_recipe.dart';
import '../repositories/calendar_repository.dart';

class GetUserRecipesUseCase {
  const GetUserRecipesUseCase(this._repository);

  final CalendarRepository _repository;

  Future<List<SavedRecipe>> call() => _repository.getUserRecipes();
}
