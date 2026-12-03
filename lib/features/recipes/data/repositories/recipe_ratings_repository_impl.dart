import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/recipe_rating.dart';
import '../../domain/failures/recipes_failure.dart';
import '../../domain/repositories/recipe_ratings_repository.dart';
import '../datasources/recipe_ratings_remote_data_source.dart';

class RecipeRatingsRepositoryImpl implements RecipeRatingsRepository {
  RecipeRatingsRepositoryImpl({
    required RecipeRatingsRemoteDataSource remoteDataSource,
  }) : _remote = remoteDataSource;

  final RecipeRatingsRemoteDataSource _remote;

  @override
  Future<List<RecipeRating>> getSavedRatings() async {
    try {
      return await _remote.getSavedRatings();
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  @override
  Future<RecipeRating> saveRecipeToRatings({required String recipeId}) async {
    try {
      return await _remote.saveRecipeToRatings(recipeId: recipeId);
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  @override
  Future<RecipeRating> rateRecipe({
    required String ratingId,
    required int rating,
    String? comment,
  }) async {
    try {
      return await _remote.rateRecipe(
        ratingId: ratingId,
        rating: rating,
        comment: comment,
      );
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  RecipesFailure _mapInfraError(Object error) {
    if (error is RecipesFailure) return error;
    if (error is PostgrestException) {
      return RecipesFailure(error.message);
    }
    if (error is SocketException) {
      return const RecipesFailure('NETWORK_ERROR');
    }
    return RecipesFailure(error.toString());
  }
}
