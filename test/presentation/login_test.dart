import 'package:board_gamer_app/presentation/widgets/login.dart';
import 'package:board_gamer_app/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../mocks/mock_login_data.dart';

void main() {
  Finder fieldWithLabel(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
  }

  final usernameField = fieldWithLabel('Username');
  final passwordField = fieldWithLabel('Password');
  final loginButton = find.widgetWithText(ElevatedButton, 'Anmelden');

  Future<void> setupWidget(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme(),
        home: const Scaffold(
          body: LoginWidget(),
        ),
      ),
    );
  }

  String fieldText(WidgetTester tester, Finder field) {
    return tester.widget<TextField>(field).controller!.text;
  }

  group('LoginWidget', () {
    testWidgets('displays username field, password field and login button',
        (WidgetTester tester) async {
      await setupWidget(tester);

      expect(usernameField, findsOneWidget);
      expect(passwordField, findsOneWidget);
      expect(loginButton, findsOneWidget);
    });

    testWidgets('shows errors when username and password are empty',
        (WidgetTester tester) async {
      await setupWidget(tester);

      await tester.tap(loginButton);
      await tester.pump();

      expect(find.text('Username darf nicht leer sein!'), findsOneWidget);
      expect(find.text('Password darf nicht leer sein!'), findsOneWidget);
    });

    testWidgets('shows error when username contains invalid characters',
        (WidgetTester tester) async {
      await setupWidget(tester);

      await tester.enterText(
          usernameField, MockLoginData.usernameWithSpecialChars);
      await tester.enterText(passwordField, MockLoginData.validPassword);
      await tester.tap(loginButton);
      await tester.pump();

      expect(find.text('Verwendung ungueltiger Zeichen!'), findsOneWidget);
    });

    testWidgets('shows error when password has less than 8 characters',
        (WidgetTester tester) async {
      await setupWidget(tester);

      await tester.enterText(usernameField, MockLoginData.validUsername);
      await tester.enterText(passwordField, MockLoginData.shortPassword);
      await tester.tap(loginButton);
      await tester.pump();

      expect(
        find.text('Password muss mindestens 8 Zeichen besitzen!'),
        findsOneWidget,
      );
    });

    testWidgets('shows no password error when password has exactly 8 characters',
        (WidgetTester tester) async {
      await setupWidget(tester);

      await tester.enterText(usernameField, MockLoginData.validUsername);
      await tester.enterText(passwordField, MockLoginData.passwordWithMinLength);
      await tester.tap(loginButton);
      await tester.pump();

      expect(
        find.text('Password muss mindestens 8 Zeichen besitzen!'),
        findsNothing,
      );
      expect(find.text('Password darf nicht leer sein!'), findsNothing);
    });

    testWidgets(
        'shows snackbar, clears password and keeps username on failed login',
        (WidgetTester tester) async {
      await setupWidget(tester);

      await tester.enterText(usernameField, MockLoginData.validUsername);
      await tester.enterText(passwordField, MockLoginData.validPassword);
      await tester.tap(loginButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Login fehlgeschlagen!'), findsOneWidget);
      expect(fieldText(tester, passwordField), isEmpty);
      expect(fieldText(tester, usernameField), MockLoginData.validUsername);
    });
  });
}
