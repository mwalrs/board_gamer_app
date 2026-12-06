import 'package:board_gamer_app/presentation/screens/food_overview_screen.dart';
import 'package:board_gamer_app/themes/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('Firebase successfully initialized for preview!');

  runApp(const MyPreviewApp());
}

class MyPreviewApp extends StatelessWidget {
  const MyPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Board Gamer App (Preview)',
      theme: AppTheme.theme(),
      home: FoodOverviewScreen(
        eventId: 'preview_event_1',
        currentUserId: 'preview_user_1',
        eventDateTime: DateTime.now().add(const Duration(hours: 48)),
        hostName: 'Max (Host)',
        isVotingOpen: true,
        isCurrentUserHost: true,
      ),
    );
  }
}
