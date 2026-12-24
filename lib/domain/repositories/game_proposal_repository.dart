import '../entities/game_proposal.dart';

abstract class GameProposalRepository {
  Future<List<GameProposal>> getProposals(String eventId);

  // Die `id` wird vom Repository erzeugt (ueber Firestore), nicht uebergeben
  //fixed durch required es gibt keinen id-Parameter mehr
  Future<void> addProposal(
      String eventId, {
        required String name,
        required String suggestedBy,
        required List<String> voterIds,
      });
  //Stimme des Users fuer einen Vorschlag hinzufuegen
  Future<void> addVote(
      String eventId,
      String proposalId, {
        required String userId,
  });
  //Game speichern und Status setzen
  Future<void> setSelectedGame(String eventId, {required String gameName});

}