import 'package:board_gamer_app/presentation/screens/login_screen.dart';
import 'package:board_gamer_app/presentation/screens/event_overview.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool? isLoggedIn;

  @override
  void initState() {
    super.initState();

    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    var authenticated = false;

    try {
      FirebaseAuth.instance.authStateChanges().listen((User? user) {
        if (user != null) {
          authenticated = true;
        }
      });
    } catch (e) {
      debugPrint(e.toString());
    }

    // checks if state is still available
    if (!mounted) {
      return;
    }

    setState(() {
      isLoggedIn = authenticated;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoggedIn == null || isLoggedIn == false) {
      return const LoginScreen();
    }

    return const EventOverviewScreen();
  }
}
