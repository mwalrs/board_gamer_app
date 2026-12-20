import 'package:flutter/material.dart';
import '../../../domain/entities/food_order.dart';
import '../../../themes/colors.dart';
import '../../../themes/text_theme.dart';

class MultiItemOrderCard extends StatelessWidget {
  final FoodOrder order;

  const MultiItemOrderCard({
    super.key,
    required this.order,
  });

  String _formatEuro(double value) {
    return '${value.toStringAsFixed(2).replaceAll('.', ',')} €';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Username & Subtotal
            Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  size: 20,
                  color: BoardGameColors.defaultText,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.userName,
                    style: textTheme.labelMedium,
                  ),
                ),
                Text(
                  _formatEuro(order.totalPrice),
                  style: textTheme.bodyMediumAccentBold,
                ),
              ],
            ),
            const Divider(height: 20),

            // User's positions
            if (order.items.isEmpty)
              Text(
                'Keine Artikel bestellt',
                style: textTheme.bodyMediumMuted,
              )
            else
              ...List.generate(order.items.length, (index) {
                final item = order.items[index];
                final hasNote = item.note.trim().isNotEmpty;

                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index < order.items.length - 1 ? 10.0 : 0.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.dish,
                              style: textTheme.bodyMediumSemiBold,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _formatEuro(item.price),
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      if (hasNote) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Hinweis: ${item.note.trim()}',
                          style: textTheme.bodyMediumMuted,
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
