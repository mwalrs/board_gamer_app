import 'package:flutter/material.dart';
import '../../domain/entities/game_proposal.dart';
import '../../domain/usecases/game_proposal_usecases.dart'; // GameProposalException
import '../../domain/usecases/game_voting_usecases.dart';
import '../widgets/game_selection/event_notice_box.dart';
import '../widgets/game_selection/game_selection_list.dart';
import 'package:board_gamer_app/themes/colors.dart';

class GameSelectionScreen extends StatefulWidget {
  final List<GameProposal> games;
  final GameVotingUsecases usecases;
  final String eventId;
  final String userId;
  final bool isVotingOpen;

  const GameSelectionScreen({
    super.key,
    required this.games,
    required this.usecases,
    required this.eventId,
    required this.userId,
    this.isVotingOpen = true,
  });

  @override
  State<GameSelectionScreen> createState() => _GameSelectionScreenState();
}

class _GameSelectionScreenState extends State<GameSelectionScreen> {
  String? _selectedGameId;
  late bool _hasVoted;
  String? _fehler;

  @override
  void initState() {
    super.initState();
    // Hat die Person schon abgestimmt? (aus den Daten)
    _hasVoted = widget.usecases.hasVoted(widget.games, widget.userId);
  }

  Future<void> _onSavePressed() async {
    if (_selectedGameId == null) return;

    final selectedGame =
    widget.games.firstWhere((game) => game.id == _selectedGameId);

    try {
      await widget.usecases.vote(
        eventId: widget.eventId,
        userId: widget.userId,
        proposalId: selectedGame.id,
      );
    } on GameProposalException catch (e) {
      if (!mounted) return;
      setState(() => _fehler = e.message);
      return;
    } catch (_) {
      // alle anderen Fehler, zum Beispiel Firestore oder kein Netz
      if (!mounted) return;
      setState(() =>
      _fehler = 'Speichern fehlgeschlagen. Bitte versuche es erneut.');
      return;
    }

    if (!mounted) return;
    setState(() {
      _hasVoted = true;
      _fehler = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Stimme für „${selectedGame.name}“ abgegeben.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final canVote = widget.isVotingOpen && !_hasVoted;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spielauswahl'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                const EventNoticeBox(),
                const SizedBox(height: 20),
                Text(
                  'Welches Spiel soll gespielt werden?',
                  style: textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Text('Gib eine Stimme ab.', style: textTheme.bodyMedium),
                const SizedBox(height: 8),
                Text(
                  'Die Abstimmung wird 12 Stunden vor dem Spieltermin '
                      'geschlossen.',
                  style: textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),

                // Spieleliste fuer Abstimmung
                GameSelectionList(
                  games: widget.games,
                  selectedGameId: _selectedGameId,
                  enabled: canVote,
                  currentUserId: widget.userId,
                  onChanged: (String? value) {
                    setState(() => _selectedGameId = value);
                  },
                ),
                if (_fehler != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _fehler!,
                    style: textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  'Nach dem Speichern ist die Stimmabgabe endgültig '
                      'und kann nicht rückgängig gemacht werden.',
                  style: textTheme.bodyMedium?.copyWith(color: BoardGameColors.muted),
                ),
              ],
            ),
          ),

          // fixed Speicherbutton, scrollt nicht mit.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                  canVote && _selectedGameId != null ? _onSavePressed : null,
                  child: const Text('Auswahl speichern'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}