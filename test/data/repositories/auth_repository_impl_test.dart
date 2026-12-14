import 'package:board_gamer_app/data/repositories/auth_repository_impl.dart';
import 'package:board_gamer_app/domain/exceptions/auth_exception.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

void main() {
  late MockFirebaseAuth auth;
  late AuthRepositoryImpl repository;

  setUp(() {
    auth = MockFirebaseAuth();
    repository = AuthRepositoryImpl(auth: auth);
  });

  void stubSignIn(Future<UserCredential> Function() answer) {
    when(
      () => auth.signInWithEmailAndPassword(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) => answer());
  }

  Matcher throwsAuthException(String message) => throwsA(
    isA<AuthException>().having((e) => e.message, 'message', message),
  );

  group('AuthRepositoryImpl.login', () {
    test('signs in with trimmed email and unchanged password', () async {
      stubSignIn(() async => MockUserCredential());

      await repository.login('  nutzer1@example.com ', ' Passwort123 ');

      verify(
        () => auth.signInWithEmailAndPassword(
          email: 'nutzer1@example.com',
          password: ' Passwort123 ',
        ),
      ).called(1);
    });

    test('maps invalid-credential to wrong credentials message', () {
      stubSignIn(() => throw FirebaseAuthException(code: 'invalid-credential'));

      expect(
        repository.login('nutzer1@example.com', 'Passwort123'),
        throwsAuthException('E-Mail oder Passwort ist falsch.'),
      );
    });

    test('maps network-request-failed to connection message', () {
      stubSignIn(
        () => throw FirebaseAuthException(code: 'network-request-failed'),
      );

      expect(
        repository.login('nutzer1@example.com', 'Passwort123'),
        throwsAuthException('Keine Internetverbindung.'),
      );
    });

    test('maps unknown firebase code to generic message', () {
      stubSignIn(() => throw FirebaseAuthException(code: 'something-new'));

      expect(
        repository.login('nutzer1@example.com', 'Passwort123'),
        throwsAuthException('Login fehlgeschlagen.'),
      );
    });

    test('maps non-firebase errors to generic retry message', () {
      stubSignIn(() => throw StateError('unexpected'));

      expect(
        repository.login('nutzer1@example.com', 'Passwort123'),
        throwsAuthException('Login fehlgeschlagen. Bitte versuche es erneut.'),
      );
    });
  });

  group('AuthRepositoryImpl.authStateChanges', () {
    test('emits true for a signed in user and false after sign out', () {
      when(() => auth.authStateChanges())
          .thenAnswer((_) => Stream.fromIterable([MockUser(), null]));

      expect(repository.authStateChanges(), emitsInOrder([true, false]));
    });
  });
}
