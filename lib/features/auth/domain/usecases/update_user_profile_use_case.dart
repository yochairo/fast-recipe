import '../entities/user_profile.dart';
import '../repositories/auth_repository.dart';

class UpdateUserProfileUseCase {
  const UpdateUserProfileUseCase(this._repository);

  final AuthRepository _repository;

  Future<UserProfile> call(UserProfile profile) =>
      _repository.updateUserProfile(profile);
}
