class InvalidRestaurantDataException implements Exception {
  final String message;
  const InvalidRestaurantDataException(this.message);

  @override
  String toString() => message;
}

class OrderAlreadyCompletedException implements Exception {
  final String message;
  const OrderAlreadyCompletedException([
    this.message =
        'Die Bestellung wurde bereits abgeschlossen. Das Restaurant kann nicht mehr geändert werden.',
  ]);

  @override
  String toString() => message;
}

class OrderPhaseNotOpenException implements Exception {
  final String message;
  const OrderPhaseNotOpenException([
    this.message =
    'Die Bestellphase ist aktuell nicht geöffnet. Bitte warte, bis der Host ein Restaurant festgelegt hat.',
  ]);

  @override
  String toString() => message;
}

class InvalidFoodOrderException implements Exception {
  final String message;
  const InvalidFoodOrderException(this.message);

  @override
  String toString() => message;
}