import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/failures/calendar_failure.dart';
import '../models/saved_recipe_model.dart';

abstract class CalendarRemoteDataSource {
  Future<List<SavedRecipeModel>> getUserRecipes();
}

class CalendarRemoteDataSourceImpl implements CalendarRemoteDataSource {
  const CalendarRemoteDataSourceImpl({required SupabaseClient supabaseClient})
      : _supabase = supabaseClient;

  final SupabaseClient _supabase;

  @override
  Future<List<SavedRecipeModel>> getUserRecipes() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const CalendarFailure('NO_AUTH_SESSION');
    }

    final response = await _supabase
        .from('recipes')
        .select()
        .eq('user_id', user.id)
        .eq('is_active', true)
        .order('created_at', ascending: false);

    return (response as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(SavedRecipeModel.fromRemote)
        .toList();
  }
}
