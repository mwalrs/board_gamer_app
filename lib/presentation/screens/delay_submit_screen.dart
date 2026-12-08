import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../data/datasources/delay_notice_remote_data_source.dart';
import '../../data/repositories/delay_notice_repository_impl.dart';
import '../../domain/entities/delay_notice.dart';
import '../../domain/repositories/delay_notice_repository.dart';
import '../../domain/usecases/delay_submit_usecase.dart';
import '../widgets/delay/delay_input_form.dart';

class DelaySubmitScreen extends StatefulWidget {
  final String eventId;
  final String currentUserId;
  final DelayNoticeRepository? repository;

  const DelaySubmitScreen({
    super.key,
    required this.eventId,
    required this.currentUserId,
    this.repository,
  });

  @override
  State<DelaySubmitScreen> createState() => _DelaySubmitScreenState();
}

class _DelaySubmitScreenState extends State<DelaySubmitScreen> {
  final TextEditingController _delayController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final DelaySubmitUseCase _submitUseCase =
  DelaySubmitUseCase(
    widget.repository ??
        DelayNoticeRepositoryImpl(
          DelayNoticeRemoteDataSource(),
        ),
  );

  bool _isSaving = false;

  Future<void> _onSavePressed() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);

    try {
      final notice = DelayNotice(
        id: const Uuid().v4(),
        eventId: widget.eventId,
        senderId: widget.currentUserId,
        delayMinutes: int.parse(_delayController.text.trim()),
      );

      await _submitUseCase.execute(notice);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deine Verspätung wurde gespeichert.'),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Fehler beim Speichern. Bitte versuche es erneut.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Verspätung mitteilen',
          style: textTheme.labelMedium,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Gut, dass du Bescheid gibst!',
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Informiere die anderen Teilnehmer, damit sie wissen, '
                      'dass sie etwas später mit dir rechnen können.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                DelayInputForm(
                  controller: _delayController,
                  formKey: _formKey,
                  enabled: !_isSaving,
                ),
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _onSavePressed,
                  child: _isSaving
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    'Verspätung senden',
                    style: textTheme.labelMedium,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
