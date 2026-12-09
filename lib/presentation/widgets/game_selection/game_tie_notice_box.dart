import 'package:flutter/material.dart';
import 'package:board_gamer_app/themes/colors.dart';
import '../../../domain/entities/game_proposal.dart';

class GameTieNoticeBox extends StatelessWidget {
  final List<GameProposal> tiedGames;

  const GameTieNoticeBox({super.key, required this.tiedGames});

  String get _gameNames {
    final names = tiedGames.map((game) => game.name).toList();
    if (names.length <= 1) return names.join();
    return '${names.sublist(0, names.length - 1).join(', ')} '
        'und ${names.last}';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: BoardGameColors.accent100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BoardGameColors.accent400),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: BoardGameColors.accent700),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: textTheme.bodyMedium,
                children: [
                  TextSpan(
                    text: 'Abstimmung beendet: ',
                    style: textTheme.labelMedium,
                  ),
                  TextSpan(text: '$_gameNames haben gleich viele Stimmen.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}