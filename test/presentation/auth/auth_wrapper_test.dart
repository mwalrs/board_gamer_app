import 'dart:async';

import 'package:board_gamer_app/presentation/auth/auth_wrapper.dart';
import 'package:board_gamer_app/presentation/screens/event_overview.dart';
import 'package:board_gamer_app/presentation/screens/login_screen.dart';
import 'package:board_gamer_app/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks/mock_auth_repository.dart';

void main() {
  late MockAuthRepository repository;
  late StreamController<bool> authState;

  setUp(() {
    repository = MockAuthRepository();
    authState = StreamController<bool>();
    when(() => repository.authStateChanges())
        .thenAnswer((_) => authState.stream);
  });

  tearDown(() => authState.close());

  Future<void> setupWidget(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme(),
        home: AuthWrapper(repository: repository),
      ),
    );
  }

  group('AuthWrapper', () {
    testWidgets('shows loading indicator until auth state is known', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.byType(EventOverviewScreen), findsNothing);
    });

    testWidgets('shows EventOverviewScreen when user is logged in', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      authState.add(true);
      await tester.pump();

      expect(find.byType(EventOverviewScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });

    testWidgets('shows LoginScreen when user is not logged in', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      authState.add(false);
      await tester.pump();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(EventOverviewScreen), findsNothing);
    });

    testWidgets('switches to EventOverviewScreen after login', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);
      authState.add(false);
      await tester.pump();

      authState.add(true);
      await tester.pump();

      expect(find.byType(EventOverviewScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });
  });
}
