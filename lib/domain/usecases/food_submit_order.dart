import '../entities/food_order.dart';
import '../entities/food_order_item.dart';
import '../entities/task_status.dart';
import '../exceptions/food_exceptions.dart';
import '../repositories/food_repository.dart';
import 'food_calculate_group_order.dart';
import 'food_check_order_window.dart';

export '../exceptions/food_exceptions.dart';

class SubmitFoodOrderUseCase {
  static const int maxItemsPerOrder = 5;

  // Erlaubt nicht-negative Dezimalzahlen mit Punkt oder Komma und max. 2 Nachkommastellen.
  // Weist Buchstaben, Minuszeichen, Währungssymbole, NaN, Infinity & 1e3 ab.
  static final RegExp _pricePattern = RegExp(r'^\d+(?:[.,]\d{1,2})?$');

  final FoodRepository _repository;
  final CalculateGroupOrderSummaryUseCase _calculator;
  final CheckOrderWindowUseCase _orderWindowUseCase;

  SubmitFoodOrderUseCase(
    this._repository, {
    CalculateGroupOrderSummaryUseCase? calculator,
    CheckOrderWindowUseCase? orderWindowUseCase,
  })  : _calculator = calculator ?? CalculateGroupOrderSummaryUseCase(),
        _orderWindowUseCase =
            orderWindowUseCase ?? CheckOrderWindowUseCase(_repository);

  static String? validateDish(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bitte Gericht oder Artikelnummer eingeben.';
    }
    return null;
  }

  /// Parst eine Benutzereingabe (z. B. "11,50" oder "11.50").
  /// Gibt null bei ungültigen Eingaben zurück.
  static double? parsePrice(String? rawText) {
    if (rawText == null) return null;
    final trimmed = rawText.trim();
    if (trimmed.isEmpty || !_pricePattern.hasMatch(trimmed)) return null;

    final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite || parsed < 0) return null;
    return parsed;
  }

  static String? validatePriceInput(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bitte Preis eingeben.';
    }
    if (parsePrice(value) == null) {
      return 'Bitte gültigen Preis eingeben (z. B. 11,50).';
    }
    return null;
  }

  /// Überwacht den Bestellstatus in Echtzeit.
  Stream<TaskStatus> watchFoodStatus(String eventId) {
    return _orderWindowUseCase.watchFoodStatus(eventId);
  }

  /// Lädt die bereits gespeicherte Bestellung des aktuell angemeldeten Nutzers.
  Future<FoodOrder?> getOrderForCurrentUser(String eventId) {
    return _repository.getOrderForCurrentUser(eventId);
  }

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

    final sanitizedItems = <FoodOrderItem>[];
    for (final item in items) {
      if (item.dish.trim().isEmpty) {
        throw const InvalidFoodOrderException(
          'Jeder Artikel muss eine gültige Bezeichnung enthalten.',
        );
      }
      if (!item.price.isFinite || item.price < 0) {
        throw const InvalidFoodOrderException(
          'Der Einzelpreis eines Artikels muss eine gültige, nicht-negative Zahl sein.',
        );
      }
      sanitizedItems.add(
        FoodOrderItem(
          dish: item.dish.trim(),
          price: double.parse(item.price.toStringAsFixed(2)),
          note: item.note.trim(),
        ),
      );
    }

    final currentStatus = await _repository.getFoodStatus(eventId);
    _orderWindowUseCase.ensureOrderEditable(currentStatus);

    // Leere Artikelliste ist erlaubt und ergibt 0.0 €
    final totalPrice = _calculator.calculateOrderTotal(sanitizedItems);

    final order = FoodOrder(
      id: userId,
      userName: userName.trim().isEmpty ? 'Spieler' : userName.trim(),
      items: List.unmodifiable(sanitizedItems),
      totalPrice: totalPrice,
    );

    await _repository.saveOrder(eventId: eventId, order: order);
    return order;
  }
}