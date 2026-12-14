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
