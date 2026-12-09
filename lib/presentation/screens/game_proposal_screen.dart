import 'package:flutter/material.dart';
import 'package:board_gamer_app/themes/colors.dart'; // theme package
import '../widgets/game_selection/event_notice_box.dart';

class GameProposalScreen extends StatefulWidget {
  const GameProposalScreen({super.key});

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

  void _speichern() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _fehler = 'Bitte einen Spielnamen eingeben');
      return;
    }
    setState(() => _fehler = null);
    // Später: Vorschlag in Firebase speichern.
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Vorschlag „$name“ gespeichert')),
    );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    // theme:text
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
            // theme: formColor
            color: BoardGameColors.formColor,
            child: SafeArea(   // um Button aus Systemleiste zu heben
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16), //unten von 28 auf 16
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