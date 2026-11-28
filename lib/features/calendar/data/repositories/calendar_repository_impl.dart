import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/saved_recipe.dart';
import '../../domain/failures/calendar_failure.dart';
import '../../domain/repositories/calendar_repository.dart';
import '../datasources/calendar_remote_data_source.dart';

class CalendarRepositoryImpl implements CalendarRepository {
  CalendarRepositoryImpl({
    required CalendarRemoteDataSource remoteDataSource,
  }) : _remote = remoteDataSource;

  final CalendarRemoteDataSource _remote;

  @override
  Future<List<SavedRecipe>> getUserRecipes() async {
    try {
      return await _remote.getUserRecipes();
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  CalendarFailure _mapInfraError(Object error) {
    if (error is CalendarFailure) return error;
    if (error is PostgrestException) {
      return CalendarFailure(error.message);
    }
    if (error is SocketException) {
      return const CalendarFailure('NETWORK_ERROR');
    }
    return CalendarFailure(error.toString());
  }
}
