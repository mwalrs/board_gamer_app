import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/domain/entities/delay_notice.dart';
import 'package:board_gamer_app/domain/entities/delay_notice_display.dart';
import 'package:board_gamer_app/domain/repositories/delay_notice_repository.dart';
import 'package:board_gamer_app/presentation/screens/delay_submit_screen.dart';

class FakeDelayNoticeRepository implements DelayNoticeRepository {
  DelayNotice? savedNotice;
  bool shouldThrow = false;

  @override
  Future<void> saveDelayNotice(DelayNotice notice) async {
    if (shouldThrow) {
      throw Exception('Save failed');
    }

    savedNotice = notice;
  }

  @override
  Future<List<DelayNoticeDisplay>> getDelayNoticesForEvent(
      String eventId,
      ) async {
    return [];
  }
}

void main() {
  late FakeDelayNoticeRepository repository;

  setUp(() {
    repository = FakeDelayNoticeRepository();
  });

  Widget createWidget() {
    return MaterialApp(
      home: Scaffold(
        body: DelaySubmitScreen(
          eventId: 'test_event_123',
          currentUserId: 'test_user_123',
          repository: repository,
        ),
      ),
    );
  }

  group('DelaySubmitScreen', () {
    testWidgets('zeigt die Eingabemaske an', (tester) async {
      await tester.pumpWidget(createWidget());

      expect(find.text('Verspätung mitteilen'), findsOneWidget);
      expect(find.text('Gut, dass du Bescheid gibst!'), findsOneWidget);
      expect(
        find.text('Wie viele Minuten wirst du dich verspäten?'),
        findsOneWidget,
      );
      expect(find.text('Verspätung senden'), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('zeigt einen Fehler bei leerer Eingabe', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.tap(find.text('Verspätung senden'));
      await tester.pump();

      expect(
        find.text('Bitte gib eine Verspätung ein.'),
        findsOneWidget,
      );
      expect(repository.savedNotice, isNull);
    });

    testWidgets('zeigt einen Fehler bei einer Verspätung von 0 Minuten',
            (tester) async {
          await tester.pumpWidget(createWidget());

          await tester.enterText(find.byType(TextFormField), '0');
          await tester.tap(find.text('Verspätung senden'));
          await tester.pump();

          expect(
            find.text('Bitte gib eine gültige Minutenzahl ein.'),
            findsOneWidget,
          );
          expect(repository.savedNotice, isNull);
        });

    testWidgets('speichert eine gültige Verspätung', (tester) async {
      await tester.pumpWidget(createWidget());

      await tester.enterText(find.byType(TextFormField), '15');
      await tester.tap(find.text('Verspätung senden'));
      await tester.pump();

      expect(repository.savedNotice, isNotNull);
      expect(repository.savedNotice!.eventId, 'test_event_123');
      expect(repository.savedNotice!.senderId, 'test_user_123');
      expect(repository.savedNotice!.delayMinutes, 15);
    });

    testWidgets('zeigt eine Fehlermeldung bei einem Speicherfehler',
            (tester) async {
          repository.shouldThrow = true;

          await tester.pumpWidget(createWidget());

          await tester.enterText(find.byType(TextFormField), '15');
          await tester.tap(find.text('Verspätung senden'));
          await tester.pump();
          await tester.pump();

          expect(
            find.text('Fehler beim Speichern. Bitte versuche es erneut.'),
            findsOneWidget,
          );
        });
  });
}
