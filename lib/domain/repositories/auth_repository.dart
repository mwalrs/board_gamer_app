abstract class AuthRepository {

  Future<bool> isLoggedIn();

  Future<void> login(String email, String password);
}