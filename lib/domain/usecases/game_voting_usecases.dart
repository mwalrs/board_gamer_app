import '../entities/game_proposal.dart';
import '../repositories/game_proposal_repository.dart';
import 'game_proposal_usecases.dart'; // wegen GameProposalException

class GameVotingUsecases {
  final GameProposalRepository repository;

  const GameVotingUsecases(this.repository);

  // Hat die Person ihre Stimme fuer ein Spiel von anderen schon abgegeben?
  bool hasVoted(List<GameProposal> proposals, String userId) {
    return proposals.any(
          (p) => p.suggestedBy != userId && p.voterIds.contains(userId),
    );
  }

  // Gibt Spiele mit meisten Stimmen zurueck.
  List<GameProposal> getWinners(List<GameProposal> proposals) {
    if (proposals.isEmpty) return[]; //exit wenn Liste leer sonst crash bei .reduce ->
    final maxVotes = proposals.map((p) => p.voterIds.length).reduce((a, b) => a > b ? a : b);
    //Spiele ohne maxVotes aussortieren, Rest in Liste aufnehmen
    return proposals.where((p) => p.voterIds.length == maxVotes).toList();
  }
  Future<void> vote({
    required String eventId,
    required String userId,
    required String proposalId,
  }) async {
    final proposals = await repository.getProposals(eventId);

    //Vorschlag gibs?  - Zum Testen
    final matches = proposals.where((p) => p.id == proposalId);
    if (matches.isEmpty) {
      throw const GameProposalException('Spiel nicht gefunden');
    }
    final proposal = matches.first;

    //Autostimme fuers eigene Game schon gesetzt?
    if (proposal.suggestedBy == userId) {
      throw const GameProposalException(
        'Du hast schon fuer dein eigenes Spiel abgestimmt',
      );
    }

    //noch Stimme uebrig?
    if (hasVoted(proposals, userId)) {
      throw const GameProposalException('Du hast bereits abgestimmt');
    }

    //Stimme speichern
    await repository.addVote(eventId, proposalId, userId: userId);
  }

  // Gastgeber legt Spiel fest
  Future<void> setSelectedGame({
    required String eventId,
    required String hostId,    // richtiges Attribut?
    required String userId,
    required String gameName,
  }) async {
    //nur Gastgeber kann entscheiden
    if (userId != hostId) {
      throw const GameProposalException('Nur der Gastgeber darf das Spiel festlegen!');
    }

    final proposals = await repository.getProposals(eventId);
    final winners = getWinners(proposals);

    //Nur bei Gleichstand (min 2 Spiele)
    if (winners.length < 2) {
      throw const GameProposalException('Es gibt keinen Gleichstand!');
    }

    //nur eines der gleichauf liegenden Spiele
    final isTied = winners.any((p) => p.name == gameName);
    if (!isTied) {
      throw const GameProposalException("Spiel liegt nicht gleichauf!");
    }

    await repository.setSelectedGame(eventId, gameName: gameName);
  }
}