import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/datasources/recipe_ratings_remote_data_source.dart';
import '../../data/repositories/recipe_ratings_repository_impl.dart';
import '../../domain/entities/recipe_rating.dart';
import '../../domain/repositories/recipe_ratings_repository.dart';
import '../../domain/usecases/get_saved_ratings_use_case.dart';
import '../../domain/usecases/rate_recipe_use_case.dart';
import '../../domain/usecases/save_recipe_to_ratings_use_case.dart';

// ── DI Providers ──────────────────────────────────────────────────────

final recipeRatingsRemoteDataSourceProvider =
    Provider<RecipeRatingsRemoteDataSource>((ref) {
      return RecipeRatingsRemoteDataSourceImpl(
        supabaseClient: Supabase.instance.client,
      );
    });

final recipeRatingsRepositoryProvider = Provider<RecipeRatingsRepository>((
  ref,
) {
  return RecipeRatingsRepositoryImpl(
    remoteDataSource: ref.watch(recipeRatingsRemoteDataSourceProvider),
  );
});

final getSavedRatingsUseCaseProvider = Provider<GetSavedRatingsUseCase>((ref) {
  return GetSavedRatingsUseCase(ref.watch(recipeRatingsRepositoryProvider));
});

final saveRecipeToRatingsUseCaseProvider =
    Provider<SaveRecipeToRatingsUseCase>((ref) {
      return SaveRecipeToRatingsUseCase(
        ref.watch(recipeRatingsRepositoryProvider),
      );
    });

final rateRecipeUseCaseProvider = Provider<RateRecipeUseCase>((ref) {
  return RateRecipeUseCase(ref.watch(recipeRatingsRepositoryProvider));
});

// ── State Notifier ────────────────────────────────────────────────────

final savedRecipeRatingsProvider =
    AsyncNotifierProvider<SavedRecipeRatingsNotifier, List<RecipeRating>>(
      SavedRecipeRatingsNotifier.new,
    );

class SavedRecipeRatingsNotifier extends AsyncNotifier<List<RecipeRating>> {
  @override
  Future<List<RecipeRating>> build() async {
    return ref.watch(getSavedRatingsUseCaseProvider).call();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(getSavedRatingsUseCaseProvider).call(),
    );
  }

  Future<RecipeRating> saveRecipe(String recipeId) async {
    final saved = await ref
        .read(saveRecipeToRatingsUseCaseProvider)
        .call(recipeId: recipeId);

    final current = state.valueOrNull ?? const <RecipeRating>[];
    final exists = current.any((item) => item.id == saved.id);
    final updatedList = exists
        ? current.map((item) => item.id == saved.id ? saved : item).toList()
        : [saved, ...current];
    state = AsyncValue.data(updatedList);
    return saved;
  }

  Future<RecipeRating> rateRecipe({
    required String ratingId,
    required int rating,
    String? comment,
  }) async {
    final updated = await ref
        .read(rateRecipeUseCaseProvider)
        .call(ratingId: ratingId, rating: rating, comment: comment);

    final current = state.valueOrNull ?? const <RecipeRating>[];
    final updatedList = current
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
    state = AsyncValue.data(updatedList);
    return updated;
  }
}
