import 'package:board_gamer_app/domain/entities/game_proposal.dart';
import 'package:board_gamer_app/domain/repositories/game_proposal_repository.dart';
import 'package:board_gamer_app/domain/usecases/game_voting_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

// Fake Repository
class FakeGameProposalRepository implements GameProposalRepository {
  @override
  Future<List<GameProposal>> getProposals(String eventId) async => [];

  @override
  Future<void> addProposal(
      String eventId, {
        required String name,
        required String suggestedBy,
        required List<String> voterIds,
      }) async {}

  @override
  Future<void> addVote(
      String eventId,
      String proposalId, {
        required String userId,
      }) async {}
}

void main() {
  late GameVotingUsecases usecases;

  //jeweils neuer testcase
  setUp(() {
    usecases = GameVotingUsecases(FakeGameProposalRepository());
  });

  group('getWinners', () {
    test('klares Ergebnis', () {
      const dnd = GameProposal(
          id: '1',
          name: 'Dungeons & Dragons',
          suggestedBy: 'alex',
          voterIds: ['alex', 'max', 'sarah']
      );
      const heroquest = GameProposal(
        id: '2',
        name: 'Heroquest',
        suggestedBy: 'marie',
        voterIds: ['marie'],
      );
      const monopoly = GameProposal(
        id: '3',
        name: 'Monopoly',
        suggestedBy: 'max',
        voterIds: ['max'],
      );

      final result = usecases.getWinners([dnd, heroquest, monopoly]);

      expect(result, [dnd]);
    });

    test('Gleichstand', () {
      const dnd = GameProposal(
        id: '1',
        name: 'Dungeons & Dragons',
        suggestedBy: 'alex',
        voterIds: ['alex', 'max'],
      );
      const heroquest = GameProposal(
        id: '2',
        name: 'Heroquest',
        suggestedBy: 'max',
        voterIds: ['marie', 'sarah'],
      );
      const monopoly = GameProposal(
        id: '3',
        name: 'Monopoly',
        suggestedBy: 'max',
        voterIds: ['max'],
      );
      const schach = GameProposal(
        id: '4',
        name: 'Schach',
        suggestedBy: 'sarah',
        voterIds: ['sarah'],
      );

      final result = usecases.getWinners([dnd, heroquest, monopoly, schach]);

      expect(result, [dnd, heroquest]);
    });

    test('leere Vorschlaege', () {
      final result = usecases.getWinners([]);

      expect(result, isEmpty);
    });
  });
}