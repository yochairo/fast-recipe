import '../entities/user_balance.dart';
import '../repositories/balance_repository.dart';

class GetBalanceUseCase {
  const GetBalanceUseCase(this._repository);

  final BalanceRepository _repository;

  Future<UserBalance> call() => _repository.getOrResetBalance();
}
