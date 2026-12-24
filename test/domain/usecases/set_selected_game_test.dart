//mit KI generiert!!!
import 'package:board_gamer_app/domain/entities/game_proposal.dart';
import 'package:board_gamer_app/domain/repositories/game_proposal_repository.dart';
import 'package:board_gamer_app/domain/usecases/game_voting_usecases.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/domain/usecases/game_proposal_usecases.dart';

class FakeGameProposalRepository implements GameProposalRepository {
  final List<GameProposal> existing;
  int setSelectedGameCalls = 0;
  String? savedEventId;
  String? savedGameName;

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
      }) async {}

  @override
  Future<void> setSelectedGame(
      String eventId, {
        required String gameName,
      }) async {
    setSelectedGameCalls++;
    savedEventId = eventId;
    savedGameName = gameName;
  }
}

void main() {
  group('setSelectedGame', () {
    // Gleichstand: beide Spiele haben 2 Stimmen
    final monopoly = GameProposal(
      id: '1',
      name: 'Monopoly',
      suggestedBy: 'alex',
      voterIds: ['alex', 'max'],
    );
    final schach = GameProposal(
      id: '2',
      name: 'Schach',
      suggestedBy: 'marie',
      voterIds: ['marie', 'sarah'],
    );

    test('speichert Spiel bei Gleichstand durch Gastgeber:in', () async {
      final repository = FakeGameProposalRepository(
        existing: [monopoly, schach],
      );
      final usecases = GameVotingUsecases(repository);

      await usecases.setSelectedGame(
        eventId: 'event1',
        hostId: 'alex',
        userId: 'alex',
        gameName: 'Monopoly',
      );

      expect(repository.setSelectedGameCalls, 1);
      expect(repository.savedEventId, 'event1');
      expect(repository.savedGameName, 'Monopoly');
    });

    test('lehnt Gast ab', () async {
      final repository = FakeGameProposalRepository(
        existing: [monopoly, schach],
      );
      final usecases = GameVotingUsecases(repository);

      await expectLater(
        usecases.setSelectedGame(
          eventId: 'event1',
          hostId: 'alex',
          userId: 'max', // nicht die Gastgeber:in
          gameName: 'Monopoly',
        ),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.setSelectedGameCalls, 0);
    });

    test('lehnt ab, wenn es keinen Gleichstand gibt', () async {
      // Monopoly hat 3 Stimmen, Schach nur 2: klarer Gewinner
      final klarerGewinner = GameProposal(
        id: '1',
        name: 'Monopoly',
        suggestedBy: 'alex',
        voterIds: ['alex', 'max', 'sarah'],
      );
      final repository = FakeGameProposalRepository(
        existing: [klarerGewinner, schach],
      );
      final usecases = GameVotingUsecases(repository);

      await expectLater(
        usecases.setSelectedGame(
          eventId: 'event1',
          hostId: 'alex',
          userId: 'alex',
          gameName: 'Monopoly',
        ),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.setSelectedGameCalls, 0);
    });

    test('lehnt Spiel ab, das nicht gleichauf liegt', () async {
      // Heroquest hat nur 1 Stimme, liegt also hinter dem Gleichstand
      final heroquest = GameProposal(
        id: '3',
        name: 'Heroquest',
        suggestedBy: 'sarah',
        voterIds: ['sarah'],
      );
      final repository = FakeGameProposalRepository(
        existing: [monopoly, schach, heroquest],
      );
      final usecases = GameVotingUsecases(repository);

      await expectLater(
        usecases.setSelectedGame(
          eventId: 'event1',
          hostId: 'alex',
          userId: 'alex',
          gameName: 'Heroquest',
        ),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.setSelectedGameCalls, 0);
    });

    test('lehnt ab, wenn es keine Vorschlaege gibt', () async {
      final repository = FakeGameProposalRepository();
      final usecases = GameVotingUsecases(repository);

      await expectLater(
        usecases.setSelectedGame(
          eventId: 'event1',
          hostId: 'alex',
          userId: 'alex',
          gameName: 'Monopoly',
        ),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.setSelectedGameCalls, 0);
    });
  });
}