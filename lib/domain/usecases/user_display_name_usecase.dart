import '../repositories/user_repository.dart';

class UserDisplayNameUseCase {
  final UserRepository _repository;

  UserDisplayNameUseCase(this._repository);

  Future<String> execute(String userId) async {
    return await _repository.getUserDisplayName(userId);
  }
}