import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:board_gamer_app/domain/entities/restaurant.dart';
import 'package:board_gamer_app/domain/entities/task_status.dart';
import 'package:board_gamer_app/domain/repositories/food_repository.dart';
import 'package:board_gamer_app/domain/usecases/food_complete_group_order.dart';

class MockFoodRepository extends Mock implements FoodRepository {}

void main() {
  late MockFoodRepository mockRepository;
  late CompleteGroupOrderUseCase useCase;

  setUp(() {
    mockRepository = MockFoodRepository();
    useCase = CompleteGroupOrderUseCase(mockRepository);
  });

  group('CompleteGroupOrderUseCase', () {
    test('should transition foodStatus to completed when order is in_progress and restaurant exists', () async {
      // ARRANGE
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.inProgress);
      when(() => mockRepository.getSelectedRestaurant('event_1'))
          .thenAnswer((_) async => const Restaurant(
        id: 'selected',
        name: 'Pizzeria Da Luigi',
        menu: 'https://luigi-pizza.de/menue',
      ));
      when(() => mockRepository.completeGroupOrder('event_1'))
          .thenAnswer((_) async {});

      // ACT
      await useCase.execute(eventId: 'event_1');

      // ASSERT
      verify(() => mockRepository.completeGroupOrder('event_1')).called(1);
    });

    test('should throw OrderAlreadyCompletedException if already completed', () async {
      // ARRANGE
      when(() => mockRepository.getFoodStatus('event_1'))
          .thenAnswer((_) async => TaskStatus.completed);

      // ACT & ASSERT
      expect(
            () => useCase.execute(eventId: 'event_1'),
        throwsA(isA<OrderAlreadyCompletedException>()),
      );

      verifyNever(() => mockRepository.completeGroupOrder(any()));
    });
  });
}