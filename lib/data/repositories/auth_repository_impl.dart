import 'package:board_gamer_app/domain/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthRepositoryImpl implements AuthRepository {

  final FirebaseAuth _auth;
  AuthRepositoryImpl({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;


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
  Future<void> login(String email, String password) async {
    try {

      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

      
    } on FirebaseAuthException catch (e) {
      debugPrint(e.stackTrace.toString());
      throw Exception(_messageFor(e.code));
    } catch (e) {
      debugPrint(e.toString());
      throw Exception("Login failed. Please try again.");
    }
  }

  String _messageFor(String code) => switch (code) {
        'invalid-credential' ||
        'user-not-found' ||
        'wrong-password' =>
          'E-mail or password is not correct.',
        'invalid-email' => 'Invalid mail.',
        'user-disabled' => 'Account was disabled.',
        'too-many-requests' =>
          'Too many attempts. Wait a moment and try again.',
        'network-request-failed' => 'No internet connection.',
        _ => 'Login failed.',
      };

}