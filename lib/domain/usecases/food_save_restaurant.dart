import '../entities/restaurant.dart';
import '../entities/task_status.dart';
import '../exceptions/food_exceptions.dart';
import '../repositories/food_repository.dart';

export '../exceptions/food_exceptions.dart';

class SaveSelectedRestaurantUseCase {
  static const String defaultRestaurantDocId = 'selected';

  final FoodRepository _repository;

  SaveSelectedRestaurantUseCase(this._repository);

  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bitte gib den Namen des Restaurants ein.';
    }
    return null;
  }

  static String normalizeMenuUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return trimmed;
    if (!trimmed.contains('://')) {
      return 'https://$trimmed';
    }
    return trimmed;
  }

  static String? validateMenuUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bitte gib einen Link zur Speisekarte oder Bestellseite ein.';
    }
    final normalized = normalizeMenuUrl(value);
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        !uri.host.contains('.')) {
      return 'Bitte gib eine gültige URL ein (z. B. https://... oder www.beispiel.de).';
    }
    return null;
  }

  /// Checks whether a URL is syntactically valid and uses http or https
  bool isValidMenuUrl(String url) => validateMenuUrl(url) == null;

  /// Fetches the current foodStatus for an event from the repository
  Future<TaskStatus> getCurrentFoodStatus(String eventId) {
    return _repository.getFoodStatus(eventId);
  }

  /// Watches the current foodStatus for an event in realtime
  Stream<TaskStatus> watchFoodStatus(String eventId) {
    return _repository.watchFoodStatus(eventId);
  }

  /// Loads the currently selected restaurant for an event
  Future<Restaurant?> getSelectedRestaurant(String eventId) {
    return _repository.getSelectedRestaurant(eventId);
  }

  /// Determines the target status when saving the restaurant:
  /// Changes from ‘pending’ to ‘in_progress’
  TaskStatus resolveNextFoodStatus(TaskStatus currentFoodStatus) {
    if (currentFoodStatus == TaskStatus.completed) {
      throw const OrderAlreadyCompletedException();
    }
    return TaskStatus.inProgress;
  }

  /// Validates name & menu URL, checks current foodStatus from the database,
  /// saves the restaurant atomically and sets foodStatus to ‘in_progress’.
  /// Returns the saved [Restaurant].
  Future<Restaurant> execute({
    required String eventId,
    required String name,
    required String menuUrl,
    String restaurantId = defaultRestaurantDocId,
  }) async {
    final nameError = validateName(name);
    if (nameError != null) {
      throw InvalidRestaurantDataException(nameError);
    }

    final urlError = validateMenuUrl(menuUrl);
    if (urlError != null) {
      throw InvalidRestaurantDataException(urlError);
    }

    final currentFoodStatus = await _repository.getFoodStatus(eventId);
    final nextStatus = resolveNextFoodStatus(currentFoodStatus);

    final restaurant = Restaurant(
      id: restaurantId,
      name: name.trim(),
      menu: normalizeMenuUrl(menuUrl),
    );

    await _repository.saveSelectedRestaurant(
      eventId: eventId,
      restaurant: restaurant,
      newFoodStatus: nextStatus,
    );

    return restaurant;
  }
}
