import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/domain/entities/food_order.dart';
import 'package:board_gamer_app/domain/entities/food_order_item.dart';
import 'package:board_gamer_app/domain/usecases/food_calculate_group_order.dart';

void main() {
  late CalculateGroupOrderSummaryUseCase useCase;

  setUp(() {
    useCase = CalculateGroupOrderSummaryUseCase();
  });

  group('CalculateGroupOrderSummaryUseCase', () {
    test('should return 0.0 € for an empty order item list', () {
      // ACT
      final total = useCase.calculateOrderTotal(const []);

      // ASSERT
      expect(total, 0.0);
    });

    test('should calculate grand total across multiple users including empty 0€ orders', () {
      // ARRANGE
      const orders = [
        FoodOrder(
          id: 'user_1',
          userName: 'Nutzer1',
          items: [
            FoodOrderItem(dish: 'Pizza Salami', price: 10.50),
            FoodOrderItem(dish: 'Cola', price: 2.50),
          ],
          totalPrice: 13.00,
        ),
        FoodOrder(
          id: 'user_2',
          userName: 'Nutzer2 (bestellt nichts)',
          items: [],
          totalPrice: 0.0,
        ),
        FoodOrder(
          id: 'user_3',
          userName: 'Nutzer3',
          items: [
            FoodOrderItem(dish: 'Pasta', price: 11.90),
          ],
          totalPrice: 11.90,
        ),
      ];

      // ACT
      final summary = useCase.execute(orders);

      // ASSERT
      expect(summary.orderCount, 3);
      expect(summary.totalItemCount, 3);
      expect(summary.totalAmount, 24.90);
      expect(summary.orderTotalsByUserId['user_1'], 13.00);
      expect(summary.orderTotalsByUserId['user_2'], 0.0);
      expect(summary.orderTotalsByUserId['user_3'], 11.90);
    });

    test('should return zero summary when no orders exist', () {
      // ACT
      final summary = useCase.execute(const []);

      // ASSERT
      expect(summary.orderCount, 0);
      expect(summary.totalItemCount, 0);
      expect(summary.totalAmount, 0.0);
      expect(summary.orderTotalsByUserId, isEmpty);
    });
  });
}