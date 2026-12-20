import '../entities/cuisine.dart';
import '../entities/food_order.dart';
import '../entities/food_vote.dart';
import '../entities/restaurant.dart';
import '../entities/task_status.dart';

abstract class FoodRepository {
  /// Saves the vote of a user for an event
  Future<void> submitVote({
    required String eventId,
    required String userId,
    required Cuisine cuisine,
  });

  /// Load all votes for an event
  Future<List<FoodVote>> getVotesForEvent(String eventId);

  /// Gets all votes for an event in realtime
  Stream<List<FoodVote>> watchVotesForEvent(String eventId);

  /// Saves or updates the selected restaurant for an event and updates foodStatus
  Future<void> saveSelectedRestaurant({
    required String eventId,
    required Restaurant restaurant,
    required TaskStatus newFoodStatus,
  });

  /// Loads the currently selected restaurant for an event (null if not set yet)
  Future<Restaurant?> getSelectedRestaurant(String eventId);

  /// Loads the current foodStatus for an event
  Future<TaskStatus> getFoodStatus(String eventId);

  /// Watches the current foodStatus for an event in realtime
  Stream<TaskStatus> watchFoodStatus(String eventId);

  /// Saves or updates a user's food order (blocked if foodStatus is not inProgress)
  /// and returns the persisted order (including its resolved document ID).
  Future<FoodOrder> saveOrder({
    required String eventId,
    required FoodOrder order,
  });

  /// Loads the current user's saved food order for an event (null if none exists)
  Future<FoodOrder?> getOrderForCurrentUser(String eventId);

  /// Loads all food orders for an event
  Future<List<FoodOrder>> getOrdersForEvent(String eventId);

  /// Watches all food orders for an event in realtime
  Stream<List<FoodOrder>> watchOrdersForEvent(String eventId);

  /// Transitions foodStatus to completed to finalize the group order
  Future<void> completeGroupOrder(String eventId);
}