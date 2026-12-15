import 'package:board_gamer_app/data/repositories/auth_repository_impl.dart';
import 'package:board_gamer_app/domain/repositories/auth_repository.dart';
import 'package:board_gamer_app/presentation/auth/auth_wrapper.dart';
import 'package:board_gamer_app/themes/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('Firebase successfully initialized!');

  runApp(MyApp(authRepository: AuthRepositoryImpl()));
}

class MyApp extends StatelessWidget {
  final AuthRepository authRepository;

  const MyApp({super.key, required this.authRepository});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Board Gamer App',
      theme: AppTheme.theme(),
      home: AuthWrapper(repository: authRepository),
    );
  }
}
