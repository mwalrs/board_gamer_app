import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/delay_notice_submit_model.dart';
import '../../data/datasources/delay_notice_remote_data_source.dart';
import '../../themes/text_theme.dart';

class DelaySubmitWidget extends StatefulWidget {
  final String eventId;
  final String senderId;

  const DelaySubmitWidget({
    super.key,
    required this.eventId,
    required this.senderId,
  });

  @override
  State<DelaySubmitWidget> createState() => _DelaySubmitWidgetState();
}

class _DelaySubmitWidgetState extends State<DelaySubmitWidget> {
  final TextEditingController _delayController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _remoteDataSource = DelayNoticeRemoteDataSource();

  bool _isSending = false;

  Future<void> _speichern() async {
    if (!_formKey.currentState!.validate()) return;

    final delay = int.parse(_delayController.text);

    setState(() => _isSending = true);

    try {
      final notice = DelayNoticeSubmitModel(
        id: const Uuid().v4(),
        eventId: widget.eventId,
        senderId: widget.senderId,
        delayMinutes: delay,
      );

      await _remoteDataSource.saveDelayNotice(notice);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Verspätung wurde gespeichert.',
            style: TextStyle(fontFamily: 'Archivo'),
          ),
        ),
      );

      _delayController.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Senden fehlgeschlagen.',
            style: TextStyle(fontFamily: 'Archivo'),
          ),
        ),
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
    final textTheme = BoardGameTextTheme.customTextTheme();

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
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: textTheme.bodyMedium,
                  decoration: const InputDecoration(
                    labelText: 'Verspätung',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Bitte gib eine Verspätung ein.';
                    }

                    final delay = int.tryParse(value);

                    if (delay == null || delay <= 0) {
                      return 'Bitte gib eine gültige Minutenzahl ein.';
                    }

                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Minuten',
                style: textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'hast.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSending ? null : _speichern,
              child: _isSending
                  ? const CircularProgressIndicator()
                  : Text(
                'Senden',
                style: textTheme.labelMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}