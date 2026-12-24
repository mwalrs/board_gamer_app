import 'package:board_gamer_app/domain/entities/game_proposal.dart';
import 'package:board_gamer_app/domain/repositories/game_proposal_repository.dart';
import 'package:board_gamer_app/domain/usecases/game_voting_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/domain/usecases/game_proposal_usecases.dart';

// Fake Repository
class FakeGameProposalRepository implements GameProposalRepository {
  final List<GameProposal> existing;

  int addVoteCalls = 0;
  String? votedProposalId;
  String? votedUserId;

  FakeGameProposalRepository({this.existing = const []});

  @override
  Future<List<GameProposal>> getProposals(String eventId) async => existing;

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
      }) async {
        addVoteCalls++;
        votedProposalId = proposalId;
        votedUserId = userId;
  }

  Future<void> setSelectedGame(
      String eventId, {
        required String gameName,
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
        suggestedBy: 'marie',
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

  group('hasVoted', () {
    test('false, wenn die Person nur ihre automatische Stimme hat', () {
      const dnd = GameProposal(
        id: '1',
        name: 'Dungeons & Dragons',
        suggestedBy: 'alex',
        voterIds: ['alex'],
      );
      expect(usecases.hasVoted([dnd], 'alex'), false);
    });

    test('true, wenn die Person fuer das Spiel einer anderen gestimmt hat', () {
      const dnd = GameProposal(
        id: '1',
        name: 'Dungeons & Dragons',
        suggestedBy: 'alex',
        voterIds: ['alex', 'max'],
      );

      expect(usecases.hasVoted([dnd], 'max'), true);
    });

    test('false, wenn nur jemand anderes gestimmt hat', () {
      const dnd = GameProposal(
        id: '1',
        name: 'Dungeons & Dragons',
        suggestedBy: 'alex',
        voterIds: ['alex', 'max'],
      );

      expect(usecases.hasVoted([dnd], 'sarah'), false);
    });
  });

  // ab hier KI generierter Code!!!

  group('vote', () {
    test('speichert die Stimme fuer das Spiel einer anderen Person', () async {
      const dnd = GameProposal(
        id: '1',
        name: 'Dungeons & Dragons',
        suggestedBy: 'alex',
        voterIds: ['alex'],
      );
      final repository = FakeGameProposalRepository(existing: [dnd]);
      final usecases = GameVotingUsecases(repository);

      await usecases.vote(eventId: 'e1', userId: 'max', proposalId: '1');

      expect(repository.addVoteCalls, 1);
      expect(repository.votedProposalId, '1');
      expect(repository.votedUserId, 'max');
    });

    test('lehnt eine Stimme fuer das eigene Spiel ab', () async {
      const dnd = GameProposal(
        id: '1',
        name: 'Dungeons & Dragons',
        suggestedBy: 'alex',
        voterIds: ['alex'],
      );
      final repository = FakeGameProposalRepository(existing: [dnd]);
      final usecases = GameVotingUsecases(repository);

      await expectLater(
        usecases.vote(eventId: 'e1', userId: 'alex', proposalId: '1'),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.addVoteCalls, 0);
    });

    test('lehnt eine zweite Stimme ab', () async {
      const dnd = GameProposal(
        id: '1',
        name: 'Dungeons & Dragons',
        suggestedBy: 'alex',
        voterIds: ['alex', 'max'], // max hat schon gestimmt
      );
      const heroquest = GameProposal(
        id: '2',
        name: 'Heroquest',
        suggestedBy: 'marie',
        voterIds: ['marie'],
      );
      final repository = FakeGameProposalRepository(
        existing: [dnd, heroquest],
      );
      final usecases = GameVotingUsecases(repository);

      await expectLater(
        usecases.vote(eventId: 'e1', userId: 'max', proposalId: '2'),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.addVoteCalls, 0);
    });

    test('lehnt eine Stimme fuer ein unbekanntes Spiel ab', () async {
      const dnd = GameProposal(
        id: '1',
        name: 'Dungeons & Dragons',
        suggestedBy: 'alex',
        voterIds: ['alex'],
      );
      final repository = FakeGameProposalRepository(existing: [dnd]);
      final usecases = GameVotingUsecases(repository);

      await expectLater(
        usecases.vote(eventId: 'e1', userId: 'max', proposalId: '99'),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.addVoteCalls, 0);
    });
  });
}