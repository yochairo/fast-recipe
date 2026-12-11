import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../auth/presentation/state/auth_providers.dart';
import '../../data/datasources/balance_remote_data_source.dart';
import '../../data/repositories/balance_repository_impl.dart';
import '../../domain/entities/user_balance.dart';
import '../../domain/repositories/balance_repository.dart';
import '../../domain/usecases/consume_recipe_credit_use_case.dart';
import '../../domain/usecases/get_balance_use_case.dart';
import '../../domain/usecases/grant_ad_reward_use_case.dart';

final balanceRemoteDataSourceProvider = Provider<BalanceRemoteDataSource>((ref) {
  return BalanceRemoteDataSourceImpl(
    supabaseClient: Supabase.instance.client,
  );
});

final balanceRepositoryProvider = Provider<BalanceRepository>((ref) {
  return BalanceRepositoryImpl(
    remoteDataSource: ref.watch(balanceRemoteDataSourceProvider),
  );
});

final getBalanceUseCaseProvider = Provider<GetBalanceUseCase>((ref) {
  return GetBalanceUseCase(ref.watch(balanceRepositoryProvider));
});

final consumeRecipeCreditUseCaseProvider =
    Provider<ConsumeRecipeCreditUseCase>((ref) {
      return ConsumeRecipeCreditUseCase(ref.watch(balanceRepositoryProvider));
    });

final grantAdRewardUseCaseProvider = Provider<GrantAdRewardUseCase>((ref) {
  return GrantAdRewardUseCase(ref.watch(balanceRepositoryProvider));
});

final balanceNotifierProvider =
    AsyncNotifierProvider<BalanceNotifier, UserBalance?>(BalanceNotifier.new);

class BalanceNotifier extends AsyncNotifier<UserBalance?> {
  @override
  Future<UserBalance?> build() async {
    final userId = ref.watch(
      authNotifierProvider.select((auth) => auth.valueOrNull?.id),
    );
    if (userId == null) return null;
    return ref.watch(getBalanceUseCaseProvider).call();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => ref.read(getBalanceUseCaseProvider).call(),
    );
  }

  Future<UserBalance> consumeCredit() async {
    final updated = await ref.read(consumeRecipeCreditUseCaseProvider).call();
    state = AsyncValue.data(updated);
    return updated;
  }

  Future<UserBalance> grantAdReward() async {
    final updated = await ref.read(grantAdRewardUseCaseProvider).call();
    state = AsyncValue.data(updated);
    return updated;
  }
}
