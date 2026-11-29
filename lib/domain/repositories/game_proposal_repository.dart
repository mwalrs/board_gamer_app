import '../entities/game_proposal.dart';

abstract class GameProposalRepository {
  Future<List<GameProposal>> getProposals(String eventId);

  // Die `id` des uebergebenen Vorschlags wird ignoriert da ueber Firestore
  Future<void> addProposal(String eventId, GameProposal proposal);
}