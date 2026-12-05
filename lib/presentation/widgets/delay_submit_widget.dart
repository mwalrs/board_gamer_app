import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../themes/text_theme.dart';

class DelaySubmitWidget extends StatefulWidget {
  const DelaySubmitWidget({super.key});

  @override
  State<DelaySubmitWidget> createState() =>
      _DelaySubmitWidgetState();
}

class _DelaySubmitWidgetState extends State<DelaySubmitWidget> {
  final TextEditingController _delayController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isSending = false;

  void _speichern() {
    if (!_formKey.currentState!.validate()) return;
    _sendDelayNotification();
  }

  Future<void> _sendDelayNotification() async {
    final delay = int.tryParse(_delayController.text);

    if (delay == null || delay <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bitte gib eine gültige Verspätung ein.')),
      );
      return;
    }

    setState(() => _isSending = true);

    try {
      // TODO: Hier die Benachrichtigung an alle Teilnehmer senden.
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Verspätung wurde gesendet.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Senden fehlgeschlagen.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  void dispose() {
    _delayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = BoardGameTextTheme.accent800TextTheme();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informiere alle Teilnehmer, dass du eine Verspätung von',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _delayController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'Verspätung'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Bitte gib eine Verspätung ein.';
                    }
                    if (int.tryParse(value) == null || int.parse(value) <= 0) {
                      return 'Bitte gib eine gültige Minutenzahl ein.';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Text('Minuten', style: textTheme.bodyMedium),
            ],
          ),
          const SizedBox(height: 12),
          Text('hast.', style: textTheme.bodyMedium),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSending ? null : _speichern,
              child: const Text('Senden'),
            ),
          ),
        ],
      ),
    );
  }
}