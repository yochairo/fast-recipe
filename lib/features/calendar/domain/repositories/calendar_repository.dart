import '../entities/saved_recipe.dart';

abstract class CalendarRepository {
  Future<List<SavedRecipe>> getUserRecipes();
}
