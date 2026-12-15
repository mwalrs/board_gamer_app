import 'package:board_gamer_app/presentation/widgets/start_screen.dart';
import 'package:board_gamer_app/presentation/widgets/start_screen_test.dart';
import 'package:board_gamer_app/themes/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

const bool useTestScreen = true; // Remove once the event detail screen is implemented.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Firebase successfully initialized!');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Board Gamer App',
      theme: AppTheme.theme(),
      home: useTestScreen
          ? const StartScreenTest()  // Remove once the event detail screen is implemented.
          : const StartScreen(),
    );
  }
}
