import 'dart:async';

import 'package:board_gamer_app/domain/exceptions/auth_exception.dart';
import 'package:board_gamer_app/presentation/widgets/login.dart';
import 'package:board_gamer_app/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks/mock_auth_repository.dart';
import '../mocks/mock_login_data.dart';

void main() {
  Finder fieldWithLabel(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
  }

  final emailField = fieldWithLabel('E-Mail');
  final passwordField = fieldWithLabel('Password');
  final loginButton = find.widgetWithText(ElevatedButton, 'Anmelden');

  late MockAuthRepository repository;

  setUp(() {
    repository = MockAuthRepository();
    when(() => repository.login(any(), any())).thenAnswer((_) async {});
  });

  Future<void> setupWidget(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme(),
        home: Scaffold(body: LoginWidget(repository: repository)),
      ),
    );
  }

  Future<void> fillForm(
    WidgetTester tester,
    String email,
    String password,
  ) async {
    await tester.enterText(emailField, email);
    await tester.enterText(passwordField, password);
  }

  String fieldText(WidgetTester tester, Finder field) {
    return tester.widget<TextField>(field).controller!.text;
  }

  group('LoginWidget validation', () {
    testWidgets('displays email field, password field and login button', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      expect(emailField, findsOneWidget);
      expect(passwordField, findsOneWidget);
      expect(loginButton, findsOneWidget);
    });

    testWidgets('shows errors when email and password are empty', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      await tester.tap(loginButton);
      await tester.pump();

      expect(find.text('Email darf nicht leer sein!'), findsOneWidget);
      expect(find.text('Password darf nicht leer sein!'), findsOneWidget);
    });

    testWidgets('shows error when email is invalid', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      await fillForm(
        tester,
        MockLoginData.invalidEmail,
        MockLoginData.validPassword,
      );
      await tester.tap(loginButton);
      await tester.pump();

      expect(
        find.text('Verwendung einer ungültigen Email-Adresse'),
        findsOneWidget,
      );
    });

    testWidgets('shows error when password has less than 8 characters', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      await fillForm(
        tester,
        MockLoginData.validEmail,
        MockLoginData.shortPassword,
      );
      await tester.tap(loginButton);
      await tester.pump();

      expect(
        find.text('Password muss mindestens 8 Zeichen besitzen!'),
        findsOneWidget,
      );
    });

    testWidgets(
      'shows no password error when password has exactly 8 characters',
      (WidgetTester tester) async {
        await setupWidget(tester);

        await fillForm(
          tester,
          MockLoginData.validEmail,
          MockLoginData.passwordWithMinLength,
        );
        await tester.tap(loginButton);
        await tester.pump();

        expect(
          find.text('Password muss mindestens 8 Zeichen besitzen!'),
          findsNothing,
        );
        expect(find.text('Password darf nicht leer sein!'), findsNothing);
      },
    );

    testWidgets('does not call repository when form is invalid', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      await fillForm(
        tester,
        MockLoginData.invalidEmail,
        MockLoginData.shortPassword,
      );
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      verifyNever(() => repository.login(any(), any()));
    });
  });

  group('LoginWidget submit', () {
    testWidgets('calls repository with entered credentials on success', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      await fillForm(
        tester,
        MockLoginData.validEmail,
        MockLoginData.validPassword,
      );
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      verify(
        () => repository.login(
          MockLoginData.validEmail,
          MockLoginData.validPassword,
        ),
      ).called(1);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('accepts email with surrounding whitespace and trims it', (
      WidgetTester tester,
    ) async {
      await setupWidget(tester);

      await fillForm(
        tester,
        ' ${MockLoginData.validEmail} ',
        MockLoginData.validPassword,
      );
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(
        find.text('Verwendung einer ungültigen Email-Adresse'),
        findsNothing,
      );
      verify(
        () => repository.login(
          MockLoginData.validEmail,
          MockLoginData.validPassword,
        ),
      ).called(1);
    });

    testWidgets(
      'shows repository message, clears password and keeps email on failure',
      (WidgetTester tester) async {
        when(() => repository.login(any(), any()))
            .thenThrow(const AuthException('E-Mail oder Passwort ist falsch.'));
        await setupWidget(tester);

        await fillForm(
          tester,
          MockLoginData.validEmail,
          MockLoginData.validPassword,
        );
        await tester.tap(loginButton);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 750));

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('E-Mail oder Passwort ist falsch.'), findsOneWidget);
        expect(fieldText(tester, passwordField), isEmpty);
        expect(fieldText(tester, emailField), MockLoginData.validEmail);
      },
    );

    testWidgets('ignores further taps while login is in progress', (
      WidgetTester tester,
    ) async {
      final pendingLogin = Completer<void>();
      when(() => repository.login(any(), any()))
          .thenAnswer((_) => pendingLogin.future);
      await setupWidget(tester);

      await fillForm(
        tester,
        MockLoginData.validEmail,
        MockLoginData.validPassword,
      );
      await tester.tap(loginButton);
      await tester.pump();
      await tester.tap(loginButton);
      await tester.pump();

      verify(() => repository.login(any(), any())).called(1);

      pendingLogin.complete();
      await tester.pumpAndSettle();
    });
  });
}
