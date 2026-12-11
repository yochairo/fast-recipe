import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_balance_model.dart';

abstract class BalanceRemoteDataSource {
  Future<UserBalanceModel> getOrResetBalance();
  Future<UserBalanceModel> consumeRecipeCredit();
  Future<UserBalanceModel> grantAdRewardCredit();
}

class BalanceRemoteDataSourceImpl implements BalanceRemoteDataSource {
  const BalanceRemoteDataSourceImpl({required SupabaseClient supabaseClient})
    : _client = supabaseClient;

  final SupabaseClient _client;

  Future<UserBalanceModel> _callBalanceRpc(String fnName) async {
    final response = await _client.rpc<Map<String, dynamic>>(fnName);
    return UserBalanceModel.fromRemote(response);
  }

  @override
  Future<UserBalanceModel> getOrResetBalance() =>
      _callBalanceRpc('get_or_reset_balance');

  @override
  Future<UserBalanceModel> consumeRecipeCredit() =>
      _callBalanceRpc('consume_recipe_credit');

  @override
  Future<UserBalanceModel> grantAdRewardCredit() =>
      _callBalanceRpc('grant_ad_reward_credit');
}
