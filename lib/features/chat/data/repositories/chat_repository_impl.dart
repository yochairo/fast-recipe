import 'dart:io';

import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/recipe_generation_request.dart';
import '../../domain/entities/recipe_generation_result.dart';
import '../../domain/failures/chat_failure.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({required ChatRemoteDataSource remoteDataSource})
    : _remote = remoteDataSource;

  final ChatRemoteDataSource _remote;

  @override
  Future<RecipeGenerationResult> generateFromText({
    required String prompt,
    required String sessionId,
    RecipeGenerationContext? context,
  }) async {
    try {
      return await _remote.generateFromText(
        prompt: prompt,
        sessionId: sessionId,
        context: context,
      );
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  @override
  Future<RecipeGenerationResult> generateFromImage({
    required String prompt,
    required String imagePath,
    required String sessionId,
    RecipeGenerationContext? context,
  }) async {
    try {
      return await _remote.generateFromImage(
        prompt: prompt,
        imagePath: imagePath,
        sessionId: sessionId,
        context: context,
      );
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  @override
  Future<String> saveRecipe({
    required GeneratedRecipe recipe,
    required String languageCode,
  }) async {
    try {
      return await _remote.saveRecipe(
        recipe: recipe,
        languageCode: languageCode,
      );
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  ChatFailure _mapInfraError(Object error) {
    if (error is ChatFailure) return error;
    if (error is PostgrestException) {
      return ChatFailure(error.message);
    }
    if (error is DioException) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return const ChatFailure('TIMEOUT');
      }
      final statusCode = error.response?.statusCode;
      if (statusCode == 401) return const ChatFailure('UNAUTHORIZED');
      if (statusCode == 429) return const ChatFailure('RATE_LIMIT');
      if (statusCode != null && statusCode >= 500) {
        return const ChatFailure('SERVER_ERROR');
      }
      return ChatFailure(
        error.response?.data?.toString() ?? error.message ?? 'UNKNOWN',
      );
    }
    if (error is SocketException) {
      return const ChatFailure('NETWORK_ERROR');
    }
    return ChatFailure(error.toString());
  }
}
