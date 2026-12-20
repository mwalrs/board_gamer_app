import 'package:flutter/material.dart';
import '../../../domain/usecases/food_submit_order.dart';
import '../../../themes/colors.dart';

class OrderItemFormCard extends StatelessWidget {
  final int index;
  final TextEditingController dishController;
  final TextEditingController priceController;
  final TextEditingController noteController;
  final bool enabled;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  const OrderItemFormCard({
    super.key,
    required this.index,
    required this.dishController,
    required this.priceController,
    required this.noteController,
    required this.onRemove,
    required this.onChanged,
    this.enabled = true,
  });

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Artikel ${index + 1}',
                  style: textTheme.labelMedium,
                ),
                if (enabled)
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: BoardGameColors.accent600,
                    ),
                    tooltip: 'Artikel entfernen',
                    onPressed: onRemove,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: dishController,
              enabled: enabled,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Gericht & Nummer',
                hintText: 'z. B. Nr. 42 Pizza Diavolo',
                border: OutlineInputBorder(),
              ),
              validator: SubmitFoodOrderUseCase.validateDish,
              onChanged: (_) => onChanged(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: priceController,
              enabled: enabled,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Einzelpreis (€)',
                hintText: 'z. B. 11,50',
                border: OutlineInputBorder(),
              ),
              validator: SubmitFoodOrderUseCase.validatePriceInput,
              onChanged: (_) => onChanged(),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: noteController,
              enabled: enabled,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Sonderwünsche / Anmerkung (optional)',
                hintText: 'z. B. Ohne Zwiebeln, extra Knoblauch',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => onChanged(),
            ),
          ],
        ),
      ),
    );
  }
}