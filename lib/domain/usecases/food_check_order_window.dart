import '../entities/task_status.dart';
import '../exceptions/food_exceptions.dart';
import '../repositories/food_repository.dart';

class CheckOrderWindowUseCase {
  final FoodRepository? _repository;

  const CheckOrderWindowUseCase([this._repository]);

  /// Articles remain editable as long as the host has not yet triggered the order (TaskStatus.inProgress).
  bool isOrderEditable(TaskStatus foodStatus) =>
      foodStatus == TaskStatus.inProgress;

  /// Checks whether the host has already finalized the order.
  bool isOrderCompleted(TaskStatus foodStatus) =>
      foodStatus == TaskStatus.completed;

  /// Throws the appropriate exception if saving is not currently allowed.
  void ensureOrderEditable(TaskStatus foodStatus) {
    if (isOrderCompleted(foodStatus)) {
      throw const OrderAlreadyCompletedException(
        'Die Bestellung wurde bereits abgeschlossen. Änderungen sind nicht mehr möglich.',
      );
    }
    if (!isOrderEditable(foodStatus)) {
      throw const OrderPhaseNotOpenException();
    }
  }

  /// Monitors the order status in real time (stream from Firestore).
  Stream<TaskStatus> watchFoodStatus(String eventId) {
    final repo = _repository;
    if (repo == null) {
      throw StateError('FoodRepository ist für watchFoodStatus erforderlich.');
    }
    return repo.watchFoodStatus(eventId);
  }
}