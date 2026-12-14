import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

abstract class AuthRepository {

  Future<bool> isLoggedIn();

  Future<UserCredential> login(String email, String password);
}