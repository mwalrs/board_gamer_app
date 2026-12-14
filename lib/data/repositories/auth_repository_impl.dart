import 'package:board_gamer_app/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepositoryImpl implements AuthRepository {



  @override
  Future<bool> isLoggedIn() async {
    bool result = false;
    try {
      FirebaseAuth.instance.authStateChanges().listen((User? user) {
        if (user != null) {
          result = true;
        }
      });

      return result;
    } catch (e) {
      return result;
    }
  }

  @override
  Future<UserCredential> login(String email, String password) {
    // TODO: implement login
    throw UnimplementedError();
  }

}