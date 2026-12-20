import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:board_gamer_app/domain/entities/food_order.dart';
import 'package:board_gamer_app/domain/entities/food_order_item.dart';
import 'package:board_gamer_app/domain/entities/restaurant.dart';
import 'package:board_gamer_app/domain/entities/task_status.dart';
import 'package:board_gamer_app/domain/repositories/food_repository.dart';
import 'package:board_gamer_app/domain/usecases/food_submit_order.dart';
import 'package:board_gamer_app/presentation/screens/food_order_screen.dart';
import 'package:board_gamer_app/presentation/widgets/food/order_item_form_card.dart';
import 'package:board_gamer_app/presentation/widgets/food/order_total_summary_card.dart';
import 'package:board_gamer_app/themes/app_theme.dart';

class _MockFoodRepository extends Mock implements FoodRepository {}

void main() {
  const testRestaurant = Restaurant(
    id: 'host_1',
    name: 'Pizzeria Da Luigi',
    menu: 'https://luigi-pizza.de/menue',
  );

  group('FoodOrderScreen', () {
    testWidgets(
      'supports 0 to max 5 items dynamically and disables add button at 5 items',
          (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // ARRANGE: Starts with 0 artikels
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: const FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_3',
              currentUserName: 'Nutzer3',
              hostName: 'Nutzer1',
              restaurant: testRestaurant,
            ),
          ),
        );

        // ASSERT: Initial 0 artikel & 0,00 €
        expect(find.byType(OrderItemFormCard), findsNothing);
        expect(find.text('0,00 €'), findsOneWidget);
        expect(find.text('Artikel hinzufügen (0/5)'), findsOneWidget);

        // ACT: add 5 artikels
        for (int i = 0; i < 5; i++) {
          final addBtn = find.byIcon(Icons.add);
          await tester.ensureVisible(addBtn);
          await tester.tap(addBtn);
          await tester.pump();
        }

        // ASSERT: 5 items available and add button deactivated
        expect(find.byType(OrderItemFormCard), findsNWidgets(5));
        expect(find.text('Weiteren Artikel hinzufügen (5/5)'), findsOneWidget);

        // ACT: delete one article
        final deleteBtn = find.byIcon(Icons.delete_outline).first;
        await tester.tap(deleteBtn);
        await tester.pump();

        // ASSERT: still 4 items available
        expect(find.byType(OrderItemFormCard), findsNWidgets(4));
      },
    );

    testWidgets(
      'calculates live total price dynamically and saves valid FoodOrder',
          (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        FoodOrder? savedOrder;

        // ARRANGE
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              currentUserName: 'Nutzer2',
              hostName: 'Nutzer1',
              restaurant: testRestaurant,
              onSaveOrder: (order) async {
                savedOrder = order;
              },
            ),
          ),
        );

        // ACT 1: add first article and fill
        await tester.tap(find.text('Artikel hinzufügen (0/5)'));
        await tester.pump();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Gericht & Nummer').at(0),
          'Spaghetti Carbonara',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Einzelpreis (€)').at(0),
          '10,00',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Sonderwünsche / Anmerkung (optional)').at(0),
          'Extra Parmesan',
        );
        await tester.pump();

        // ASSERT 1: Live price shows 10,00 €
        expect(find.byType(OrderTotalSummaryCard), findsOneWidget);
        expect(find.text('10,00 €'), findsOneWidget);

        // ACT 2: Add second article and fill price input
        final addSecondBtn = find.text('Weiteren Artikel hinzufügen (1/5)');
        await tester.tap(addSecondBtn);
        await tester.pump();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Gericht & Nummer').at(1),
          'Knoblauchbrot',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Einzelpreis (€)').at(1),
          '3,50',
        );
        await tester.pump();

        // ASSERT 2: Live price calculate automatically to 13,50 €
        expect(find.text('13,50 €'), findsOneWidget);

        // ACT 3: Save order
        final saveBtn = find.widgetWithText(ElevatedButton, 'Bestellung speichern');
        await tester.tap(saveBtn);
        await tester.pumpAndSettle();

        // ASSERT 3: FoodOrder object was submitted correctly
        expect(savedOrder, isNotNull);
        expect(savedOrder!.id, 'user_2');
        expect(savedOrder!.userName, 'Nutzer2');
        expect(savedOrder!.items.length, 2);
        expect(savedOrder!.items[0].dish, 'Spaghetti Carbonara');
        expect(savedOrder!.items[0].note, 'Extra Parmesan');
        expect(savedOrder!.items[1].dish, 'Knoblauchbrot');
        expect(savedOrder!.items[1].note, '');
        expect(savedOrder!.totalPrice, 13.50);
      },
    );

    testWidgets(
      'shows error snackbar when menu URL is invalid or opening menu fails',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: const FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              currentUserName: 'Nutzer2',
              hostName: 'Nutzer1',
              restaurant: Restaurant(
                id: 'host_1',
                name: 'Pizzeria Da Luigi',
                menu: 'ungueltige-url',
              ),
            ),
          ),
        );

        await tester.tap(find.text('Speisekarte öffnen'));
        await tester.pumpAndSettle();

        expect(
          find.text('Die Speisekarte konnte nicht geöffnet werden.'),
          findsOneWidget,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              currentUserName: 'Nutzer2',
              hostName: 'Nutzer1',
              restaurant: testRestaurant,
              onOpenMenuUrl: (_) async => throw Exception('launch failed'),
            ),
          ),
        );

        await tester.tap(find.text('Speisekarte öffnen'));
        await tester.pumpAndSettle();

        expect(
          find.text('Die Speisekarte konnte nicht geöffnet werden.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'rejects letters and negative prices in form validation and blocks save',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var saveCalled = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              currentUserName: 'Nutzer2',
              hostName: 'Nutzer1',
              restaurant: testRestaurant,
              onSaveOrder: (_) async => saveCalled = true,
            ),
          ),
        );

        await tester.tap(find.text('Artikel hinzufügen (0/5)'));
        await tester.pump();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Gericht & Nummer').first,
          'Pizza Diavolo',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Einzelpreis (€)').first,
          'abc',
        );

        await tester.tap(find.widgetWithText(ElevatedButton, 'Bestellung speichern'));
        await tester.pump();

        expect(find.text('Bitte gültigen Preis eingeben (z. B. 11,50).'), findsOneWidget);
        expect(saveCalled, isFalse);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Einzelpreis (€)').first,
          '-5,00',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Bestellung speichern'));
        await tester.pump();

        expect(find.text('Bitte gültigen Preis eingeben (z. B. 11,50).'), findsOneWidget);
        expect(saveCalled, isFalse);
      },
    );

    testWidgets(
      'loads existing order, stays editable during inProgress and locks immediately on completed',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final mockRepo = _MockFoodRepository();
        final statusController = StreamController<TaskStatus>();
        addTearDown(statusController.close);

        when(() => mockRepo.watchFoodStatus('event_1'))
            .thenAnswer((_) => statusController.stream);
        when(() => mockRepo.getOrderForCurrentUser('event_1')).thenAnswer(
          (_) async => const FoodOrder(
            id: 'user_2',
            userName: 'Nutzer2',
            items: [
              FoodOrderItem(dish: 'Lasagne', price: 11.50),
            ],
            totalPrice: 11.50,
          ),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              currentUserName: 'Nutzer2',
              hostName: 'Nutzer1',
              restaurant: testRestaurant,
              submitOrderUseCase: SubmitFoodOrderUseCase(mockRepo),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Lasagne'), findsOneWidget);
        expect(find.text('11,50 €'), findsOneWidget);

        statusController.add(TaskStatus.inProgress);
        await tester.pumpAndSettle();
        expect(
          tester.widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Bestellung speichern'),
          ).onPressed,
          isNotNull,
        );

        statusController.add(TaskStatus.completed);
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Die Bestellung wurde vom Host bereits abgeschlossen. Änderungen sind nicht mehr möglich.',
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Bestellung speichern'),
          ).onPressed,
          isNull,
        );
      },
    );

    testWidgets(
      'unlocks form in realtime when status transitions from pending to inProgress',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final mockRepo = _MockFoodRepository();
        final statusController = StreamController<TaskStatus>();
        addTearDown(statusController.close);

        when(() => mockRepo.watchFoodStatus('event_1'))
            .thenAnswer((_) => statusController.stream);
        when(() => mockRepo.getOrderForCurrentUser('event_1'))
            .thenAnswer((_) async => null);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              currentUserName: 'Nutzer2',
              hostName: 'Nutzer1',
              restaurant: testRestaurant,
              foodStatus: TaskStatus.pending,
              submitOrderUseCase: SubmitFoodOrderUseCase(mockRepo),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Der Host hat noch kein Restaurant freigegeben.'),
          findsOneWidget,
        );
        expect(
          tester.widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Bestellung speichern'),
          ).onPressed,
          isNull,
        );

        statusController.add(TaskStatus.inProgress);
        await tester.pumpAndSettle();

        expect(
          find.text('Der Host hat noch kein Restaurant freigegeben.'),
          findsNothing,
        );
        expect(
          tester.widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Bestellung speichern'),
          ).onPressed,
          isNotNull,
        );
      },
    );

    testWidgets(
      'locks screen and shows snackbar if OrderAlreadyCompletedException occurs during save',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final mockRepo = _MockFoodRepository();
        final statusController = StreamController<TaskStatus>();
        addTearDown(statusController.close);

        when(() => mockRepo.watchFoodStatus('event_1'))
            .thenAnswer((_) => statusController.stream);
        when(() => mockRepo.getOrderForCurrentUser('event_1'))
            .thenAnswer((_) async => null);
        when(() => mockRepo.getFoodStatus('event_1'))
            .thenAnswer((_) async => TaskStatus.completed);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              currentUserName: 'Nutzer2',
              hostName: 'Nutzer1',
              restaurant: testRestaurant,
              foodStatus: TaskStatus.inProgress,
              submitOrderUseCase: SubmitFoodOrderUseCase(mockRepo),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.widgetWithText(ElevatedButton, 'Bestellung speichern'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Die Bestellung wurde bereits abgeschlossen. Änderungen sind nicht mehr möglich.',
          ),
          findsOneWidget,
        );
        expect(
          tester.widget<ElevatedButton>(
            find.widgetWithText(ElevatedButton, 'Bestellung speichern'),
          ).onPressed,
          isNull,
        );
      },
    );

    testWidgets(
      'does not leak validation error from deleted item to remaining item',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOrderScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              currentUserName: 'Nutzer2',
              hostName: 'Nutzer1',
              restaurant: testRestaurant,
              onSaveOrder: (_) async {},
            ),
          ),
        );

        // Add two items: item 1 invalid, item 2 valid
        await tester.tap(find.text('Artikel hinzufügen (0/5)'));
        await tester.pump();
        await tester.tap(find.text('Weiteren Artikel hinzufügen (1/5)'));
        await tester.pump();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Gericht & Nummer').at(1),
          'Pizza Salami',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Einzelpreis (€)').at(1),
          '10,50',
        );

        // Trigger validation error on item 1
        await tester.tap(find.widgetWithText(ElevatedButton, 'Bestellung speichern'));
        await tester.pump();
        expect(find.text('Bitte Gericht oder Artikelnummer eingeben.'), findsOneWidget);

        // Delete item 1 -> item 2 must remain clean without item 1's validation error
        await tester.tap(find.byIcon(Icons.delete_outline).first);
        await tester.pump();

        expect(find.byType(OrderItemFormCard), findsOneWidget);
        expect(find.text('Pizza Salami'), findsOneWidget);
        expect(find.text('Bitte Gericht oder Artikelnummer eingeben.'), findsNothing);
      },
    );
  });
}