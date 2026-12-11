import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/user_balance.dart';
import '../../domain/failures/balance_failure.dart';
import '../../domain/repositories/balance_repository.dart';
import '../datasources/balance_remote_data_source.dart';

class BalanceRepositoryImpl implements BalanceRepository {
  const BalanceRepositoryImpl({
    required BalanceRemoteDataSource remoteDataSource,
  }) : _remote = remoteDataSource;

  final BalanceRemoteDataSource _remote;

  @override
  Future<UserBalance> getOrResetBalance() async {
    try {
      return await _remote.getOrResetBalance();
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  @override
  Future<UserBalance> consumeRecipeCredit() async {
    try {
      return await _remote.consumeRecipeCredit();
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  @override
  Future<UserBalance> grantAdRewardCredit() async {
    try {
      return await _remote.grantAdRewardCredit();
    } catch (error) {
      throw _mapInfraError(error);
    }
  }

  BalanceFailure _mapInfraError(Object error) {
    if (error is BalanceFailure) return error;
    if (error is SocketException) {
      return const BalanceFailure('NETWORK_ERROR');
    }
    if (error is PostgrestException) {
      if (error.message.contains('NO_CREDITS_LEFT')) {
        return const BalanceFailure('NO_CREDITS_LEFT');
      }
      if (error.message.contains('UNAUTHORIZED')) {
        return const BalanceFailure('UNAUTHORIZED');
      }
      return BalanceFailure(error.message);
    }
    return BalanceFailure(error.toString());
  }
}
