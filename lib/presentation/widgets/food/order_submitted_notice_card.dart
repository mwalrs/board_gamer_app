import 'package:flutter/material.dart';
import '../../../themes/colors.dart';
import '../../../themes/text_theme.dart';

class OrderSubmittedNoticeCard extends StatelessWidget {
  final String hostName;

  const OrderSubmittedNoticeCard({
    super.key,
    required this.hostName,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: BoardGameColors.accent100,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: BoardGameColors.accent700,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bestellung wurde abgegeben',
                    style: textTheme.labelMediumAccent,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gastgeber $hostName hat die Sammelbestellung bereits beim Lieferdienst ausgelöst. Änderungen sind nicht mehr möglich.',
                    style: textTheme.bodyMediumAccentDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
