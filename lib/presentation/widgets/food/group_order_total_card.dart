import 'package:flutter/material.dart';
import '../../../domain/entities/food_order.dart';
import '../../../themes/colors.dart';
import '../../../themes/text_theme.dart';

class GroupOrderTotalCard extends StatelessWidget {
  final List<FoodOrder> orders;
  final String hostName;

  const GroupOrderTotalCard({
    super.key,
    required this.orders,
    required this.hostName,
  });

  String _formatEuro(double value) {
    return '${value.toStringAsFixed(2).replaceAll('.', ',')} €';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final totalOrdersCount = orders.length;
    final totalItemsCount = orders.fold<int>(
      0,
          (sum, order) => sum + order.items.length,
    );
    final grandTotal = orders.fold<double>(
      0.0,
          (sum, order) => sum + order.totalPrice,
    );

    return Card(
      color: BoardGameColors.accent100,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Gesamtabrechnung',
                  style: textTheme.bodyMediumAccent,
                ),
                Text(
                  _formatEuro(grandTotal),
                  style: textTheme.bodyMediumAccentBold,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '$totalOrdersCount ${totalOrdersCount == 1 ? 'Bestellung' : 'Bestellungen'} • $totalItemsCount ${totalItemsCount == 1 ? 'Artikel' : 'Artikel'} gesamt',
              style: textTheme.bodyMediumMuted,
            ),
            const SizedBox(height: 2),
            Text(
              'Sammelzahlung an Host ($hostName)',
              style: textTheme.bodyMediumAccentDark,
            ),
          ],
        ),
      ),
    );
  }
}
