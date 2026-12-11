import '../entities/user_balance.dart';

abstract class BalanceRepository {
  Future<UserBalance> getOrResetBalance();
  Future<UserBalance> consumeRecipeCredit();
  Future<UserBalance> grantAdRewardCredit();
}
