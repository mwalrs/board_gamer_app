import 'package:board_gamer_app/presentation/screens/login_screen.dart';
import 'package:board_gamer_app/presentation/widgets/login.dart';
import 'package:board_gamer_app/themes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_login_data.dart';

void main() {
  Finder fieldWithLabel(String label) {
    return find.byWidgetPredicate(
      (widget) => widget is TextField && widget.decoration?.labelText == label,
    );
  }

  Future<void> setupWidget(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.theme(),
        home: const LoginScreen(),
      ),
    );
  }

  group('LoginScreen', () {
    testWidgets('displays icon, title, divider and login widget',
        (WidgetTester tester) async {
      await setupWidget(tester);

      expect(find.byIcon(Icons.casino), findsOneWidget);
      expect(find.text('Board Gamer'), findsOneWidget);
      expect(find.byType(Divider), findsOneWidget);
      expect(find.byType(LoginWidget), findsOneWidget);
    });

    testWidgets('shows snackbar when login with mock credentials fails',
        (WidgetTester tester) async {
      await setupWidget(tester);

      await tester.enterText(
        fieldWithLabel('Username'),
        MockLoginData.validUsername,
      );
      await tester.enterText(
        fieldWithLabel('Password'),
        MockLoginData.validPassword,
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Anmelden'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Login fehlgeschlagen!'), findsOneWidget);
    });
  });
}
