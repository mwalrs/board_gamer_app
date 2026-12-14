import 'package:board_gamer_app/presentation/screens/login_screen.dart';
import 'package:board_gamer_app/presentation/screens/event_overview.dart';
import '../../../domain/repositories/auth_repository.dart';
import 'package:flutter/material.dart';

class AuthWrapper extends StatefulWidget {
  final AuthRepository? repository;

  const AuthWrapper({
    super.key,
    this.repository,
  });

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool? loggedIn;

  @override
  void initState() {
    super.initState();

    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    var authenticated = await widget.repository?.isLoggedIn();

    // checks if state is still available
    if (!mounted) {
      return;
    }

    setState(() {
      loggedIn = authenticated;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loggedIn == null || loggedIn == false) {
      return const LoginScreen();
    }

    return const EventOverviewScreen();
  }
}
