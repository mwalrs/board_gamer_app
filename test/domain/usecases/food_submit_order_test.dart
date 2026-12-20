import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:board_gamer_app/domain/entities/food_order.dart';
import 'package:board_gamer_app/domain/entities/food_order_item.dart';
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
          .thenAnswer((_) async => 'in_progress');
      when(() => mockRepository.saveOrder(
        eventId: any(named: 'eventId'),
        order: any(named: 'order'),
      )).thenAnswer((_) async {});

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
          .thenAnswer((_) async => 'completed');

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
  });
}