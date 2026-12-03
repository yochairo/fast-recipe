import 'package:dio/dio.dart' as dio_pkg;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/recipe_generation_result.dart';
import '../../domain/failures/chat_failure.dart';
import '../models/recipe_generation_result_model.dart';

abstract class ChatRemoteDataSource {
  Future<RecipeGenerationResultModel> generateFromText({
    required String prompt,
    required String sessionId,
  });

  Future<RecipeGenerationResultModel> generateFromImage({
    required String prompt,
    required String imagePath,
    required String sessionId,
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

  @override
  Future<RecipeGenerationResultModel> generateFromText({
    required String prompt,
    required String sessionId,
  }) async {
    final token = _getBearerToken();

    final response = await _dio.post<Map<String, dynamic>>(
      '/recipes/generate/text',
      data: {'session_id': sessionId, 'prompt': prompt},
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
  }) async {
    final token = _getBearerToken();

    final formData = dio_pkg.FormData.fromMap({
      'prompt': prompt,
      'session_id': sessionId,
      'image': await dio_pkg.MultipartFile.fromFile(
        imagePath,
        filename: imagePath.split('/').last,
      ),
    });

    final response = await _dio.post<Map<String, dynamic>>(
      '/recipes/generate',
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
