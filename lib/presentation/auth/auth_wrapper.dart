import 'package:board_gamer_app/domain/repositories/auth_repository.dart';
import 'package:board_gamer_app/presentation/screens/event_overview.dart';
import 'package:board_gamer_app/presentation/screens/login_screen.dart';
import 'package:flutter/material.dart';

class AuthWrapper extends StatelessWidget {
  final AuthRepository repository;

  const AuthWrapper({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: repository.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return LoginScreen(repository: repository);
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.data!) {
          return const EventOverviewScreen();
        }

        return LoginScreen(repository: repository);
      },
    );
  }
}
