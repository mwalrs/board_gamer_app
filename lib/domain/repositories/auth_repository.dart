abstract class AuthRepository {
  Stream<bool> authStateChanges();
  Future<void> login(String email, String password);
}
