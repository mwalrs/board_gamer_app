import '../entities/food_order.dart';
import '../entities/food_order_item.dart';
import '../exceptions/food_exceptions.dart';
import '../repositories/food_repository.dart';
import 'food_calculate_group_order.dart';

export '../exceptions/food_exceptions.dart';

class SubmitFoodOrderUseCase {
  static const int maxItemsPerOrder = 5;

  final FoodRepository _repository;
  final CalculateGroupOrderSummaryUseCase _calculator;

  SubmitFoodOrderUseCase(
      this._repository, {
        CalculateGroupOrderSummaryUseCase? calculator,
      }) : _calculator = calculator ?? CalculateGroupOrderSummaryUseCase();

  Future<FoodOrder> execute({
    required String eventId,
    required String userId,
    required String userName,
    required List<FoodOrderItem> items,
  }) async {
    if (items.length > maxItemsPerOrder) {
      throw const InvalidFoodOrderException(
        'Es können maximal $maxItemsPerOrder Artikel pro Person bestellt werden.',
      );
    }

    for (final item in items) {
      if (item.dish.trim().isEmpty) {
        throw const InvalidFoodOrderException(
          'Jeder Artikel muss eine gültige Bezeichnung enthalten.',
        );
      }
      if (item.price < 0) {
        throw const InvalidFoodOrderException(
          'Der Einzelpreis eines Artikels darf nicht negativ sein.',
        );
      }
    }

    final currentStatus = await _repository.getFoodStatus(eventId);
    if (currentStatus == 'completed') {
      throw const OrderAlreadyCompletedException();
    }
    if (currentStatus != 'in_progress') {
      throw const OrderPhaseNotOpenException();
    }

    // Leere Artikelliste ist erlaubt und ergibt 0.0 €
    final totalPrice = _calculator.calculateOrderTotal(items);

    final order = FoodOrder(
      id: userId,
      userName: userName.trim().isEmpty ? 'Spieler' : userName.trim(),
      items: List.unmodifiable(items),
      totalPrice: totalPrice,
    );

    await _repository.saveOrder(eventId: eventId, order: order);
    return order;
  }
}