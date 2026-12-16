import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:board_gamer_app/auth/auth_wrapper.dart';
import 'package:board_gamer_app/themes/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AwesomeNotifications().initialize('assets/img/icon.png', []);

  await initializeDateFormatting('de_DE');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Firebase successfully initialized!');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Board Gamer App',
      theme: AppTheme.theme(),
      home: const AuthWrapper(),
    );
  }
}
