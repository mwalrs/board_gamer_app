
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DelayInputForm extends StatelessWidget {
  final TextEditingController controller;
  final GlobalKey<FormState> formKey;
  final bool enabled;

  const DelayInputForm({
    super.key,
    required this.controller,
    required this.formKey,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wie viele Minuten wirst du dich verspäten?',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: controller,
            enabled: enabled,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            style: textTheme.bodyMedium,
            decoration: const InputDecoration(
              labelText: 'Verspätung',
              hintText: 'z. B. 15',
              prefixIcon: Icon(Icons.schedule),
              suffixText: 'Minuten',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Bitte gib eine Verspätung ein.';
              }

              final delay = int.tryParse(value.trim());

              if (delay == null || delay <= 0) {
                return 'Bitte gib eine gültige Minutenzahl ein.';
              }

              return null;
            },
          ),
        ],
      ),
    );
  }
}
