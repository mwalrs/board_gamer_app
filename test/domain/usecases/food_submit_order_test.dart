import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:board_gamer_app/domain/entities/food_order.dart';
import 'package:board_gamer_app/domain/entities/food_order_item.dart';
import 'package:board_gamer_app/domain/entities/task_status.dart';
import 'package:board_gamer_app/domain/repositories/food_repository.dart';
import 'package:board_gamer_app/domain/usecases/food_submit_order.dart';

class MockFoodRepository extends Mock implements FoodRepository {}

void main() {
  late MockFoodRepository mockRepository;
  late SubmitFoodOrderUseCase useCase;

  setUpAll(() {
    registerFallbackValue(
      const FoodOrder(id: 'fb', userName: 'Fallback', items: [], totalPrice: 0.0),
    );
  });

  setUp(() {
    mockRepository = MockFoodRepository();
    useCase = SubmitFoodOrderUseCase(mockRepository);
  });

  group('SubmitFoodOrderUseCase', () {
    test('should accept empty order list as valid with 0.0 € totalPrice', () async {
      // ARRANGE
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.inProgress);
      when(() => mockRepository.saveOrder(
        eventId: any(named: 'eventId'),
        order: any(named: 'order'),
      )).thenAnswer((invocation) async => invocation.namedArguments[#order] as FoodOrder);

      // ACT
      final savedOrder = await useCase.execute(
        eventId: 'event_1',
        userId: 'user_2',
        userName: 'Nutzer2',
        items: const [],
      );

      // ASSERT
      expect(savedOrder.items, isEmpty);
      expect(savedOrder.totalPrice, 0.0);
      verify(() => mockRepository.saveOrder(
        eventId: 'event_1',
        order: any(named: 'order'),
      )).called(1);
    });

    test('should prevent write operations on food_orders when foodStatus is completed', () async {
      // ARRANGE
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.completed);

      // ACT & ASSERT
      expect(
            () => useCase.execute(
          eventId: 'event_1',
          userId: 'user_2',
          userName: 'Nutzer2',
          items: const [
            FoodOrderItem(dish: 'Pizza Margherita', price: 9.50),
          ],
        ),
        throwsA(isA<OrderAlreadyCompletedException>()),
      );

      verifyNever(() => mockRepository.saveOrder(
        eventId: any(named: 'eventId'),
        order: any(named: 'order'),
      ));
    });

    test('should throw InvalidFoodOrderException when more than 5 items are submitted', () async {
      // ARRANGE
      final sixItems = List.generate(
        6,
            (i) => FoodOrderItem(dish: 'Gericht ${i + 1}', price: 5.0),
      );

      // ACT & ASSERT
      expect(
            () => useCase.execute(
          eventId: 'event_1',
          userId: 'user_2',
          userName: 'Nutzer2',
          items: sixItems,
        ),
        throwsA(isA<InvalidFoodOrderException>()),
      );

      verifyZeroInteractions(mockRepository);
    });

    test('should sum item prices accurately with 2-decimal rounding and trim text fields', () async {
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.inProgress);
      when(() => mockRepository.saveOrder(
            eventId: any(named: 'eventId'),
            order: any(named: 'order'),
          )).thenAnswer((invocation) async => invocation.namedArguments[#order] as FoodOrder);

      // Klassischer Gleitkomma-Fall: 0.10 + 0.20 + 11.99 + 4.21 = 16.50
      final savedOrder = await useCase.execute(
        eventId: 'event_1',
        userId: 'user_2',
        userName: '  Nutzer2  ',
        items: const [
          FoodOrderItem(
            dish: '  Pizza Margherita  ',
            price: 11.99,
            note: '  Extra Käse  ',
          ),
          FoodOrderItem(dish: 'Dip', price: 0.10),
          FoodOrderItem(dish: 'Tüte', price: 0.20),
          FoodOrderItem(dish: 'Getränk', price: 4.21),
        ],
      );

      expect(savedOrder.userName, 'Nutzer2');
      expect(savedOrder.items.first.dish, 'Pizza Margherita');
      expect(savedOrder.items.first.note, 'Extra Käse');
      expect(savedOrder.totalPrice, 16.50);
    });

    test('should allow exactly 5 items per user', () async {
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.inProgress);
      when(() => mockRepository.saveOrder(
            eventId: any(named: 'eventId'),
            order: any(named: 'order'),
          )).thenAnswer((invocation) async => invocation.namedArguments[#order] as FoodOrder);

      final fiveItems = List.generate(
        5,
        (i) => FoodOrderItem(dish: 'Gericht ${i + 1}', price: 2.50),
      );

      final savedOrder = await useCase.execute(
        eventId: 'event_1',
        userId: 'user_2',
        userName: 'Nutzer2',
        items: fiveItems,
      );

      expect(savedOrder.items.length, 5);
      expect(savedOrder.totalPrice, 12.50);
      verify(() => mockRepository.saveOrder(
            eventId: 'event_1',
            order: any(named: 'order'),
          )).called(1);
    });

    test('should reject letters, negative numbers, currency signs and non-finite price inputs', () {
      expect(SubmitFoodOrderUseCase.parsePrice('11,50'), 11.5);
      expect(SubmitFoodOrderUseCase.parsePrice('11.50'), 11.5);
      expect(SubmitFoodOrderUseCase.parsePrice('0'), 0.0);
      expect(SubmitFoodOrderUseCase.validatePriceInput('9,5'), isNull);

      final invalidInputs = [
        '',
        '   ',
        'abc',
        '12abc',
        '10€',
        '-5',
        '-5,50',
        '-0,00',
        '10,555',
        '10.5.2',
        'NaN',
        'Infinity',
        '1e3',
      ];
      for (final input in invalidInputs) {
        expect(
          SubmitFoodOrderUseCase.parsePrice(input),
          isNull,
          reason: 'Expected "$input" to be rejected',
        );
        expect(
          SubmitFoodOrderUseCase.validatePriceInput(input),
          isNotNull,
          reason: 'Expected validation error for "$input"',
        );
      }
    });

    test('should throw InvalidFoodOrderException for negative, NaN or Infinity prices and empty dish', () async {
      final invalidItems = [
        const FoodOrderItem(dish: 'Pizza', price: -1.0),
        const FoodOrderItem(dish: 'Pizza', price: double.nan),
        const FoodOrderItem(dish: 'Pizza', price: double.infinity),
        const FoodOrderItem(dish: '   ', price: 8.50),
      ];

      for (final item in invalidItems) {
        await expectLater(
          () => useCase.execute(
            eventId: 'event_1',
            userId: 'user_2',
            userName: 'Nutzer2',
            items: [item],
          ),
          throwsA(isA<InvalidFoodOrderException>()),
        );
      }

      verifyZeroInteractions(mockRepository);
    });

    test('should throw OrderPhaseNotOpenException when foodStatus is pending', () async {
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.pending);

      await expectLater(
        () => useCase.execute(
          eventId: 'event_1',
          userId: 'user_2',
          userName: 'Nutzer2',
          items: const [FoodOrderItem(dish: 'Pizza', price: 9.0)],
        ),
        throwsA(isA<OrderPhaseNotOpenException>()),
      );

      verifyNever(() => mockRepository.saveOrder(
            eventId: any(named: 'eventId'),
            order: any(named: 'order'),
          ));
    });

    test('should validate dish names properly', () {
      expect(SubmitFoodOrderUseCase.validateDish(null), isNotNull);
      expect(SubmitFoodOrderUseCase.validateDish(''), isNotNull);
      expect(SubmitFoodOrderUseCase.validateDish('   '), isNotNull);
      expect(SubmitFoodOrderUseCase.validateDish('Pizza Diavolo'), isNull);
    });

    test('should fallback empty userName to Spieler and return persisted order ID from repository', () async {
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.inProgress);
      when(() => mockRepository.saveOrder(
            eventId: any(named: 'eventId'),
            order: any(named: 'order'),
          )).thenAnswer((invocation) async {
        final passed = invocation.namedArguments[#order] as FoodOrder;
        return FoodOrder(
          id: 'firebase_auth_uid_99',
          userName: passed.userName,
          items: passed.items,
          totalPrice: passed.totalPrice,
        );
      });

      final savedOrder = await useCase.execute(
        eventId: 'event_1',
        userId: 'local_user_id',
        userName: '   ',
        items: const [FoodOrderItem(dish: 'Salat', price: 7.50)],
      );

      expect(savedOrder.id, 'firebase_auth_uid_99');
      expect(savedOrder.userName, 'Spieler');
      expect(savedOrder.totalPrice, 7.50);
    });

    test('should allow repeated edits and overwrites while foodStatus remains inProgress', () async {
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.inProgress);
      when(() => mockRepository.saveOrder(
            eventId: any(named: 'eventId'),
            order: any(named: 'order'),
          )).thenAnswer((invocation) async => invocation.namedArguments[#order] as FoodOrder);

      final firstSave = await useCase.execute(
        eventId: 'event_1',
        userId: 'user_2',
        userName: 'Nutzer2',
        items: const [FoodOrderItem(dish: 'Pizza Margherita', price: 9.50)],
      );

      final updatedSave = await useCase.execute(
        eventId: 'event_1',
        userId: 'user_2',
        userName: 'Nutzer2',
        items: const [
          FoodOrderItem(dish: 'Pizza Diavolo', price: 11.50),
          FoodOrderItem(dish: 'Cola', price: 2.50),
        ],
      );

      expect(firstSave.totalPrice, 9.50);
      expect(updatedSave.items.length, 2);
      expect(updatedSave.totalPrice, 14.00);
      verify(() => mockRepository.saveOrder(
            eventId: 'event_1',
            order: any(named: 'order'),
          )).called(2);
    });
  });
}