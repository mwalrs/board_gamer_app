import 'package:flutter/material.dart';
import 'package:board_gamer_app/themes/colors.dart'; // theme package
import '../../domain/usecases/game_proposal_usecases.dart'; // UseCase + GameProposalException
import '../widgets/game_selection/event_notice_box.dart';

class GameProposalScreen extends StatefulWidget {
  // Der Screen kennt nur den UseCase, nicht Firestore.
  final GameProposalUsecases usecases;
  final String eventId;
  final String userId;

  const GameProposalScreen({
    super.key,
    required this.usecases,
    required this.eventId,
    required this.userId,
  });

  @override
  State<GameProposalScreen> createState() => _GameProposalScreenState();
}

class _GameProposalScreenState extends State<GameProposalScreen> {
  final _controller = TextEditingController();
  String? _fehler;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _speichern() async {
    try {
      // Firestore-Anbindung: UseCase prüft Regeln und speichert per Repository
      await widget.usecases.proposeGame(
        eventId: widget.eventId,
        userId: widget.userId,
        name: _controller.text,
      );
    } on GameProposalException catch (e) {
      setState(() => _fehler = e.message);
      return;
    }

    if (!mounted) return;

    final name = _controller.text.trim();
    setState(() => _fehler = null);
    _controller.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Vorschlag „$name“ gespeichert')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spielvorschlag'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const EventNoticeBox(),
                  const SizedBox(height: 18),
                  Text('Welches Spiel möchtest du vorschlagen?',
                      style: textTheme.labelMedium),
                  const SizedBox(height: 4),
                  Text('Jede:r kann bis zu 2 Spiele vorschlagen.',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: BoardGameColors.muted)),
                  const SizedBox(height: 8),
                  Text(
                      'Die Abstimmung startet 2 Tage vor dem Spieltermin '
                          'oder sobald alle ihren Vorschlag abgegeben haben.',
                      style: textTheme.bodyMedium
                          ?.copyWith(color: BoardGameColors.muted)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: 'Spielevorschlag (max. 2)',
                      errorText: _fehler,
                      filled: true,
                      fillColor: BoardGameColors.formColor,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            color: BoardGameColors.formColor,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: _speichern,
                    child: const Text('Vorschlag speichern'),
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
