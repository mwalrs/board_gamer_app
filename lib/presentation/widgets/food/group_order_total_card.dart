import 'package:flutter/material.dart';
import '../../../domain/entities/food_order.dart';
import '../../../domain/usecases/food_calculate_group_order.dart';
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
    final summary = CalculateGroupOrderSummaryUseCase().execute(orders);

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
                  _formatEuro(summary.totalAmount),
                  style: textTheme.bodyMediumAccentBold,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${summary.orderCount} ${summary.orderCount == 1 ? 'Bestellung' : 'Bestellungen'} • ${summary.totalItemCount} ${summary.totalItemCount == 1 ? 'Artikel' : 'Artikel'} gesamt',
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