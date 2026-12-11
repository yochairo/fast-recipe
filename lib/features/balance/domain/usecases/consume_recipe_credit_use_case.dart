import '../entities/user_balance.dart';
import '../repositories/balance_repository.dart';

class ConsumeRecipeCreditUseCase {
  const ConsumeRecipeCreditUseCase(this._repository);

  final BalanceRepository _repository;

  Future<UserBalance> call() => _repository.consumeRecipeCredit();
}
