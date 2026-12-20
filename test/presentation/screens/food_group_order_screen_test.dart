import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/domain/entities/food_order.dart';
import 'package:board_gamer_app/domain/entities/food_order_item.dart';
import 'package:board_gamer_app/domain/entities/restaurant.dart';
import 'package:board_gamer_app/domain/entities/task_status.dart';
import 'package:board_gamer_app/presentation/screens/food_group_order_screen.dart';
import 'package:board_gamer_app/presentation/screens/food_overview_screen.dart';
import 'package:board_gamer_app/presentation/widgets/food/group_order_overview_section.dart';
import 'package:board_gamer_app/presentation/widgets/food/group_order_total_card.dart';
import 'package:board_gamer_app/presentation/widgets/food/multi_item_order_card.dart';
import 'package:board_gamer_app/presentation/widgets/food/order_submitted_notice_card.dart';
import 'package:board_gamer_app/themes/app_theme.dart';

void main() {
  const testRestaurant = Restaurant(
    id: 'selected',
    name: 'Pizzeria Da Luigi',
    menu: 'https://luigi-pizza.de/menue',
  );

  final sampleOrders = [
    const FoodOrder(
      id: 'user_1',
      userName: 'Nutzer1 (Host)',
      items: [
        FoodOrderItem(dish: 'Pizza Margherita', price: 9.50, note: 'Extra Basilikum'),
        FoodOrderItem(dish: 'Tiramisu', price: 4.50),
      ],
      totalPrice: 14.00,
    ),
    const FoodOrder(
      id: 'user_2',
      userName: 'Nutzer2',
      items: [
        FoodOrderItem(dish: 'Pasta Carbonara', price: 11.00),
      ],
      totalPrice: 11.00,
    ),
  ];
  group('FoodGroupOrderScreen', () {
    testWidgets(
      'displays multi-item cards per user and calculates grand total correctly',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodGroupOrderScreen(
              eventId: 'event_1',
              hostName: 'Nutzer1',
              eventDateTime: DateTime(2026, 12, 20, 19, 0),
              now: DateTime(2026, 12, 20, 17, 30),
              restaurant: testRestaurant,
              orders: sampleOrders,
              isCurrentUserHost: false,
            ),
          ),
        );

        // Multi-Item-Cards & positions were shown
        expect(find.byType(MultiItemOrderCard), findsNWidgets(2));
        expect(find.text('Pizza Margherita'), findsOneWidget);
        expect(find.text('Hinweis: Extra Basilikum'), findsOneWidget);
        expect(find.text('Tiramisu'), findsOneWidget);
        expect(find.text('Pasta Carbonara'), findsOneWidget);

        // Total billing shows 25,00 € (14,00 + 11,00) and 3 articles
        expect(find.byType(GroupOrderTotalCard), findsOneWidget);
        expect(find.text('25,00 €'), findsOneWidget);
        expect(find.textContaining('2 Bestellungen • 3 Artikel gesamt'), findsOneWidget);
      },
    );

    testWidgets(
      'shows portal button only when user is host and evening is not expired',
          (WidgetTester tester) async {
        final eventTime = DateTime(2026, 12, 20, 19, 0);
        String? openedUrl;

        // Case 1: Host & Evening is still in progress -> Button is visible and clickable
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodGroupOrderScreen(
              eventId: 'event_1',
              hostName: 'Nutzer1',
              eventDateTime: eventTime,
              now: DateTime(2026, 12, 20, 18, 0),
              restaurant: testRestaurant,
              orders: sampleOrders,
              isCurrentUserHost: true,
              onOpenPortalUrl: (url) async {
                openedUrl = url;
              },
            ),
          ),
        );

        final portalButton = find.text('Bestellportal öffnen');
        expect(portalButton, findsOneWidget);
        expect(find.text('Sammelbestellung abschließen'), findsNothing);
        await tester.tap(portalButton);
        await tester.pump();
        expect(openedUrl, 'https://luigi-pizza.de/menue');

        // Case 2: No host -> Button hidden
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodGroupOrderScreen(
              eventId: 'event_1',
              hostName: 'Nutzer1',
              eventDateTime: eventTime,
              now: DateTime(2026, 12, 20, 18, 0),
              restaurant: testRestaurant,
              orders: sampleOrders,
              isCurrentUserHost: false,
            ),
          ),
        );

        expect(find.text('Bestellportal öffnen'), findsNothing);

        // Case 3: Host, but the evening has already ended -> Button hidden
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodGroupOrderScreen(
              eventId: 'event_1',
              hostName: 'Nutzer1',
              eventDateTime: eventTime,
              now: DateTime(2026, 12, 20, 19, 30),
              restaurant: testRestaurant,
              orders: sampleOrders,
              isCurrentUserHost: true,
            ),
          ),
        );

        expect(find.text('Bestellportal öffnen'), findsNothing);
      },
    );

    testWidgets(
      'shows submitted notice card when foodStatus is completed',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodGroupOrderScreen(
              eventId: 'event_1',
              hostName: 'Nutzer1',
              eventDateTime: DateTime(2026, 12, 20, 19, 0),
              foodStatus: TaskStatus.completed,
              restaurant: testRestaurant,
              orders: sampleOrders,
              isCurrentUserHost: false,
            ),
          ),
        );

        expect(find.byType(OrderSubmittedNoticeCard), findsOneWidget);
        expect(find.text('Bestellung wurde abgegeben'), findsOneWidget);
      },
    );

    testWidgets(
      'embeds readonly group order overview at the bottom of FoodOverviewScreen',
          (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOverviewScreen(
              eventId: 'event_1',
              currentUserId: 'user_2',
              eventDateTime: DateTime(2026, 12, 20, 19, 0),
              now: DateTime(2026, 12, 20, 18, 0),
              hostName: 'Nutzer1',
              foodStatus: TaskStatus.completed,
              initialRestaurant: testRestaurant,
              groupOrders: sampleOrders,
              isCurrentUserHost: false,
            ),
          ),
        );

        // The overview is visible to everyone at the bottom of the FoodOverviewScreen
        expect(find.text('Sammelbestellung (Übersicht)'), findsOneWidget);
        expect(find.byType(OrderSubmittedNoticeCard), findsOneWidget);
        expect(find.byType(MultiItemOrderCard), findsNWidgets(2));
        expect(find.byType(GroupOrderTotalCard), findsOneWidget);
        expect(find.text('25,00 €'), findsOneWidget);

        // No portal button is visible for non-hosts
        expect(find.text('Bestellportal öffnen'), findsNothing);
      },
    );

    testWidgets(
      'completes group order in app and opens portal URL when host taps portal button',
          (WidgetTester tester) async {
        final eventTime = DateTime(2026, 12, 20, 19, 0);
        var completedCalled = false;
        String? openedUrl;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodGroupOrderScreen(
              eventId: 'event_1',
              hostName: 'Nutzer1',
              eventDateTime: eventTime,
              now: DateTime(2026, 12, 20, 18, 0),
              foodStatus: TaskStatus.inProgress,
              restaurant: testRestaurant,
              orders: sampleOrders,
              isCurrentUserHost: true,
              onCompleteGroupOrder: () async {
                completedCalled = true;
              },
              onOpenPortalUrl: (url) async {
                openedUrl = url;
              },
            ),
          ),
        );

        expect(find.byType(OrderSubmittedNoticeCard), findsNothing);

        await tester.tap(find.text('Bestellportal öffnen'));
        await tester.pumpAndSettle();

        expect(completedCalled, isTrue);
        expect(openedUrl, 'https://luigi-pizza.de/menue');
        expect(find.byType(OrderSubmittedNoticeCard), findsOneWidget);
      },
    );

    testWidgets(
      'does not render unguarded portal button in FoodOverviewScreen even for host',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(800, 3000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: FoodOverviewScreen(
              eventId: 'event_1',
              currentUserId: 'host_1',
              eventDateTime: DateTime(2026, 12, 20, 19, 0),
              now: DateTime(2026, 12, 20, 18, 0),
              hostName: 'Nutzer1',
              foodStatus: TaskStatus.inProgress,
              initialRestaurant: testRestaurant,
              groupOrders: sampleOrders,
              isCurrentUserHost: true,
            ),
          ),
        );

        expect(find.text('Sammelbestellung & Abschluss (Host)'), findsOneWidget);
        expect(find.text('Bestellportal öffnen'), findsNothing);
      },
    );

    testWidgets(
      'GroupOrderOverviewSection respects onBeforeOpenPortal when showPortalButton is enabled',
      (WidgetTester tester) async {
        var beforeOpenCalled = false;
        var portalOpened = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.theme(),
            home: Scaffold(
              body: SingleChildScrollView(
                child: GroupOrderOverviewSection(
                  orders: sampleOrders,
                  hostName: 'Nutzer1',
                  foodStatus: TaskStatus.inProgress,
                  restaurant: testRestaurant,
                  eventDateTime: DateTime(2026, 12, 20, 19, 0),
                  now: DateTime(2026, 12, 20, 18, 0),
                  isCurrentUserHost: true,
                  showPortalButton: true,
                  onBeforeOpenPortal: () async {
                    beforeOpenCalled = true;
                    return false;
                  },
                  onOpenPortalUrl: (_) async {
                    portalOpened = true;
                  },
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Bestellportal öffnen'));
        await tester.pumpAndSettle();

        expect(beforeOpenCalled, isTrue);
        expect(portalOpened, isFalse);
      },
    );
  });
}
