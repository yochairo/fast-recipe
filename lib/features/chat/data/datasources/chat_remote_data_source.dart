import 'dart:convert';

import 'package:dio/dio.dart' as dio_pkg;
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/recipe_generation_request.dart';
import '../../domain/entities/recipe_generation_result.dart';
import '../../domain/failures/chat_failure.dart';
import '../models/recipe_generation_result_model.dart';

abstract class ChatRemoteDataSource {
  Future<RecipeGenerationResultModel> generateFromText({
    required String prompt,
    required String sessionId,
    RecipeGenerationContext? context,
  });

  Future<RecipeGenerationResultModel> generateFromImage({
    required String prompt,
    required String imagePath,
    required String sessionId,
    RecipeGenerationContext? context,
  });

  Future<String> saveRecipe({
    required GeneratedRecipe recipe,
    required String languageCode,
  });
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl({
    required SupabaseClient supabaseClient,
    required String baseUrl,
  }) : _supabase = supabaseClient,
       _dio = dio_pkg.Dio(
         dio_pkg.BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 30),
           receiveTimeout: const Duration(seconds: 120),
         ),
       );

  final SupabaseClient _supabase;
  final dio_pkg.Dio _dio;

  String _getBearerToken() {
    final session = _supabase.auth.currentSession;
    if (session == null) {
      throw const ChatFailure('NO_AUTH_SESSION');
    }
    return session.accessToken;
  }

  void _logRequest({
    required String method,
    required String path,
    required Map<String, dynamic> payload,
  }) {
    if (!kDebugMode) return;
    final url = '${_dio.options.baseUrl}$path';
    debugPrint('=== [RecipeService] $method $url ===');
    debugPrint('[RecipeService] Payload: ${jsonEncode(payload)}');
  }

  Map<String, dynamic> _contextToRemoteMap(RecipeGenerationContext context) {
    return {
      'language_code': context.languageCode,
      'prep_time': context.prepTime.key,
      // Chef selector removed from UI; send empty string until backend drops field.
      'chef_style': '',
      'meal_type': context.mealType.key,
      'servings': context.servings,
      'preferences': {
        'favorite_cuisines': context.favoriteCuisines,
        'allergies': context.allergies,
        if (context.dietType != null) 'diet_type': context.dietType,
        if (context.cookingLevel != null) 'cooking_level': context.cookingLevel,
        'disliked_ingredients': context.dislikedIngredients,
      },
    };
  }

  @override
  Future<RecipeGenerationResultModel> generateFromText({
    required String prompt,
    required String sessionId,
    RecipeGenerationContext? context,
  }) async {
    final token = _getBearerToken();
    final payload = <String, dynamic>{
      'session_id': sessionId,
      'prompt': prompt,
      if (context != null) 'context': _contextToRemoteMap(context),
    };
    const path = '/recipes/generate/text';

    _logRequest(method: 'POST', path: path, payload: payload);

    final response = await _dio.post<Map<String, dynamic>>(
      path,
      data: payload,
      options: dio_pkg.Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
    );

    return _parseResponse(response);
  }

  @override
  Future<RecipeGenerationResultModel> generateFromImage({
    required String prompt,
    required String imagePath,
    required String sessionId,
    RecipeGenerationContext? context,
  }) async {
    final token = _getBearerToken();
    final filename = imagePath.split('/').last;
    final contextMap = context != null ? _contextToRemoteMap(context) : null;
    const path = '/recipes/generate';

    _logRequest(
      method: 'POST (multipart)',
      path: path,
      payload: {
        'session_id': sessionId,
        'prompt': prompt,
        if (contextMap != null) 'context': contextMap,
        'image': {'path': imagePath, 'filename': filename},
      },
    );

    final formData = dio_pkg.FormData.fromMap({
      'prompt': prompt,
      'session_id': sessionId,
      if (contextMap != null) 'context': jsonEncode(contextMap),
      'image': await dio_pkg.MultipartFile.fromFile(
        imagePath,
        filename: filename,
      ),
    });

    final response = await _dio.post<Map<String, dynamic>>(
      path,
      data: formData,
      options: dio_pkg.Options(headers: {'Authorization': 'Bearer $token'}),
    );

    return _parseResponse(response);
  }

  @override
  Future<String> saveRecipe({
    required GeneratedRecipe recipe,
    required String languageCode,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const ChatFailure('NO_AUTH_SESSION');
    }

    final inserted = await _supabase
        .from('recipes')
        .insert({
          'user_id': user.id,
          'title': recipe.title,
          'ingredients': RecipeGenerationResultModel.ingredientsToRemoteList(
            recipe.ingredients,
          ),
          'recipes': RecipeGenerationResultModel.recipeToRemoteMap(recipe),
          'recipe_language': languageCode,
          'is_public': false,
          'is_active': true,
          'created_at': DateTime.now().toUtc().toIso8601String(),
          'created_by': user.id,
        })
        .select('id')
        .single();

    return (inserted['id'] ?? '').toString();
  }

  RecipeGenerationResultModel _parseResponse(
    dio_pkg.Response<Map<String, dynamic>> response,
  ) {
    final data = response.data;
    if (data == null) {
      throw const ChatFailure('EMPTY_RESPONSE');
    }
    return RecipeGenerationResultModel.fromRemote(data);
  }
}
