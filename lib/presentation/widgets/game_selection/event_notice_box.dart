import 'package:flutter/material.dart';
import 'package:board_gamer_app/themes/colors.dart';

class EventNoticeBox extends StatelessWidget {
  const EventNoticeBox({super.key});

  Widget _zeile(TextTheme textTheme, String titel, String wert) {
    return Text.rich(
      TextSpan(
        style: textTheme.bodyMedium,
        children: [
          TextSpan(text: '$titel: ', style: textTheme.labelMedium),
          TextSpan(text: wert),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: BoardGameColors.formColor,
        border: Border.all(color: BoardGameColors.divider, width: 1.5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.calendar_month_outlined,
                color: BoardGameColors.accent500, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _zeile(textTheme, 'Spieltermin', 'Fr., 23.10.2026, 18:30–23:00'),
                _zeile(textTheme, 'Ort', 'Bergstraße 12'),
                _zeile(textTheme, 'Gastgeber:in', 'Alex'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}