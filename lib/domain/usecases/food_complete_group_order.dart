import '../entities/task_status.dart';
import '../exceptions/food_exceptions.dart';
import '../repositories/food_repository.dart';

export '../exceptions/food_exceptions.dart';

class CompleteGroupOrderUseCase {
  final FoodRepository _repository;

  CompleteGroupOrderUseCase(this._repository);

  /// Beendet den Bestellprozess in der App durch Statuswechsel auf 'completed'.
  Future<void> execute({required String eventId}) async {
    final currentStatus = await _repository.getFoodStatus(eventId);
    if (currentStatus == TaskStatus.completed) {
      throw const OrderAlreadyCompletedException();
    }
    if (currentStatus != TaskStatus.inProgress) {
      throw const OrderPhaseNotOpenException(
        'Bitte lege zuerst ein Restaurant fest, bevor die Sammelbestellung abgeschlossen wird.',
      );
    }

    final restaurant = await _repository.getSelectedRestaurant(eventId);
    if (restaurant == null || restaurant.menu.trim().isEmpty) {
      throw const InvalidRestaurantDataException(
        'Es ist kein Restaurant mit Bestell-URL hinterlegt.',
      );
    }

    await _repository.completeGroupOrder(eventId);
  }
}