import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/failures/recipes_failure.dart';
import '../models/recipe_rating_model.dart';

abstract class RecipeRatingsRemoteDataSource {
  Future<List<RecipeRatingModel>> getSavedRatings();

  Future<RecipeRatingModel> saveRecipeToRatings({required String recipeId});

  Future<RecipeRatingModel> rateRecipe({
    required String ratingId,
    required int rating,
    String? comment,
  });
}

class RecipeRatingsRemoteDataSourceImpl
    implements RecipeRatingsRemoteDataSource {
  const RecipeRatingsRemoteDataSourceImpl({
    required SupabaseClient supabaseClient,
  }) : _supabase = supabaseClient;

  final SupabaseClient _supabase;

  static const _selectClause =
      'id, recipe_id, user_id, rating, comment, created_at, recipes(*)';

  User _requireUser() {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const RecipesFailure('NO_AUTH_SESSION');
    }
    return user;
  }

  @override
  Future<List<RecipeRatingModel>> getSavedRatings() async {
    final user = _requireUser();
    final response = await _supabase
        .from('recipe_ratings')
        .select(_selectClause)
        .eq('user_id', user.id)
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(RecipeRatingModel.fromRemote)
        .toList();
  }

  @override
  Future<RecipeRatingModel> saveRecipeToRatings({
    required String recipeId,
  }) async {
    final user = _requireUser();

    final existing = await _supabase
        .from('recipe_ratings')
        .select(_selectClause)
        .eq('user_id', user.id)
        .eq('recipe_id', recipeId)
        .eq('is_active', true)
        .maybeSingle();

    if (existing != null) {
      return RecipeRatingModel.fromRemote(existing);
    }

    final inserted = await _supabase
        .from('recipe_ratings')
        .insert({
          'recipe_id': recipeId,
          'user_id': user.id,
          'rating': null,
          'comment': null,
          'is_active': true,
          'created_at': DateTime.now().toUtc().toIso8601String(),
          'created_by': user.id,
        })
        .select(_selectClause)
        .single();

    return RecipeRatingModel.fromRemote(inserted);
  }

  @override
  Future<RecipeRatingModel> rateRecipe({
    required String ratingId,
    required int rating,
    String? comment,
  }) async {
    final user = _requireUser();
    final trimmedComment = comment?.trim();

    final updated = await _supabase
        .from('recipe_ratings')
        .update({
          'rating': rating,
          'comment': (trimmedComment == null || trimmedComment.isEmpty)
              ? null
              : trimmedComment,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
          'updated_by': user.id,
        })
        .eq('id', ratingId)
        .eq('user_id', user.id)
        .select(_selectClause)
        .single();

    return RecipeRatingModel.fromRemote(updated);
  }
}
