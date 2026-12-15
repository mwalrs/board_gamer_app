import '../entities/food_order.dart';
import '../entities/food_order_item.dart';
import '../entities/group_order_summary.dart';

class CalculateGroupOrderSummaryUseCase {
  double _roundCurrency(double value) {
    return double.parse(value.toStringAsFixed(2));
  }

  /// Berechnet die Gesamtsumme einer einzelnen Bestellung.
  /// Eine leere Bestellung (0 Artikel) ergibt gültig 0.0 €.
  double calculateOrderTotal(List<FoodOrderItem> items) {
    if (items.isEmpty) return 0.0;
    final sum = items.fold<double>(0.0, (acc, item) => acc + item.price);
    return _roundCurrency(sum);
  }

  /// Berechnet die Gesamtabrechnung über alle eingegangenen Nutzerbestellungen.
  GroupOrderSummary execute(List<FoodOrder> orders) {
    var totalItems = 0;
    var grandTotal = 0.0;
    final totalsByUser = <String, double>{};

    for (final order in orders) {
      final orderTotal = order.items.isEmpty
          ? 0.0
          : calculateOrderTotal(order.items);
      totalsByUser[order.id] = orderTotal;
      totalItems += order.items.length;
      grandTotal += orderTotal;
    }

    return GroupOrderSummary(
      orderCount: orders.length,
      totalItemCount: totalItems,
      totalAmount: _roundCurrency(grandTotal),
      orderTotalsByUserId: totalsByUser,
    );
  }
}