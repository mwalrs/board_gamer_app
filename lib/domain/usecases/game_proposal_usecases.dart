import '../entities/game_proposal.dart';
import '../repositories/game_proposal_repository.dart';

//Regeln
class GameProposalException implements Exception {
  final String message;

  const GameProposalException(this.message);

  @override
  String toString() => message;
}

class GameProposalUsecases {
  static const int maxProposalsPerUser = 2;

  final GameProposalRepository repository;

  const GameProposalUsecases(this.repository);

  Future<void> proposeGame({
    required String eventId,
    required String userId,
    required String name,
  }) async {
    final trimmedName = name.trim();

    //leerer Name, nur Leerzeichen
    if (trimmedName.isEmpty) {
      throw const GameProposalException('Spielnamen eingeben');
    }

    final existing = await repository.getProposals(eventId); //Liste aus Firestore

    //max 2 Proposals pro User
    final ownCount = existing.where((p) => p.suggestedBy == userId).length;
    if (ownCount >= maxProposalsPerUser) {
      throw const GameProposalException('Du kannst maximal 2 Spiele vorschlagen');
    }

    // Duplikate
    final isDuplicate = existing.any(
          (p) => p.name.trim().toLowerCase() == trimmedName.toLowerCase(), // gross, klein
    );
    if (isDuplicate) {
      throw const GameProposalException('Spiel gibt es schon');
    }

    // automatische Stimme fürs eigene Game
    await repository.addProposal( //speichert den Vorschlag in Repo
      eventId,
      GameProposal(
        id: '',
        name: trimmedName,
        suggestedBy: userId,
        voterIds: [userId],
      ),
    );
  }
}