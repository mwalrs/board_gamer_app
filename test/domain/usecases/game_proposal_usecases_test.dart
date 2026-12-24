import 'package:board_gamer_app/domain/entities/game_proposal.dart';
import 'package:board_gamer_app/domain/repositories/game_proposal_repository.dart';
import 'package:board_gamer_app/domain/usecases/game_proposal_usecases.dart';
import 'package:flutter_test/flutter_test.dart';

// Fake Repository
class FakeGameProposalRepository implements GameProposalRepository {
  final List<GameProposal> existing;

  int addProposalCalls = 0; // Startwert   bei "1" ist gespeichert
  String? savedName;
  String? savedSuggestedBy;
  List<String>? savedVoterIds;

  FakeGameProposalRepository({this.existing = const []});

  @override
  Future<List<GameProposal>> getProposals(String eventId) async => existing;

  @override
  Future<void> addProposal(
      String eventId, {
        required String name,
        required String suggestedBy,
        required List<String> voterIds,
      }) async {
    addProposalCalls++;
    savedName = name;
    savedSuggestedBy = suggestedBy;
    savedVoterIds = voterIds;
  }

  @override
  Future<void> addVote(
      String eventId,
      String proposalId, {
        required String userId,
      }) async {}

  Future<void> setSelectedGame(
      String eventId, {
        required String gameName,
  }) async {}
}

void main() {
  group('proposeGame', () {
    test('speichert den Vorschlag mit auto Stimme', () async {
      final repository = FakeGameProposalRepository();
      final usecases = GameProposalUsecases(repository);

      await usecases.proposeGame(
        eventId: 'e1',
        userId: 'alex',
        name: 'Heroquest',
      );

      expect(repository.addProposalCalls, 1);
      expect(repository.savedName, 'Heroquest');
      expect(repository.savedSuggestedBy, 'alex');
      expect(repository.savedVoterIds, ['alex']);
    });

    test('entfernt Leerzeichen am Anfang und Ende', () async {
      final repository = FakeGameProposalRepository();
      final usecases = GameProposalUsecases(repository);

      await usecases.proposeGame(
        eventId: 'e1',
        userId: 'alex',
        name: '  Heroquest  ',
      );

      expect(repository.savedName, 'Heroquest');
    });


    //ab hier KI generiert!!!

    test('lehnt einen leeren Namen ab', () async {
      final repository = FakeGameProposalRepository();
      final usecases = GameProposalUsecases(repository);

      await expectLater(
        usecases.proposeGame(eventId: 'e1', userId: 'alex', name: ''),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.addProposalCalls, 0);
    });

    test('lehnt einen Namen nur aus Leerzeichen ab', () async {
      final repository = FakeGameProposalRepository();
      final usecases = GameProposalUsecases(repository);

      await expectLater(
        usecases.proposeGame(eventId: 'e1', userId: 'alex', name: '   '),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.addProposalCalls, 0);
    });

    test('lehnt den dritten Vorschlag einer Person ab', () async {
      const catan = GameProposal(
        id: '1',
        name: 'Catan',
        suggestedBy: 'alex',
        voterIds: ['alex'],
      );
      const carcassonne = GameProposal(
        id: '2',
        name: 'Carcassonne',
        suggestedBy: 'alex',
        voterIds: ['alex'],
      );
      final repository = FakeGameProposalRepository(
        existing: [catan, carcassonne],
      );
      final usecases = GameProposalUsecases(repository);

      await expectLater(
        usecases.proposeGame(eventId: 'e1', userId: 'alex', name: 'Heroquest'),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.addProposalCalls, 0);
    });

    test('erlaubt den zweiten Vorschlag einer Person', () async {
      const catan = GameProposal(
        id: '1',
        name: 'Catan',
        suggestedBy: 'alex',
        voterIds: ['alex'],
      );
      final repository = FakeGameProposalRepository(existing: [catan]);
      final usecases = GameProposalUsecases(repository);

      await usecases.proposeGame(
        eventId: 'e1',
        userId: 'alex',
        name: 'Heroquest',
      );

      expect(repository.addProposalCalls, 1);
    });

    test('zaehlt fuer das Limit nur die eigenen Vorschlaege', () async {
      const catan = GameProposal(
        id: '1',
        name: 'Catan',
        suggestedBy: 'max',
        voterIds: ['max'],
      );
      const carcassonne = GameProposal(
        id: '2',
        name: 'Carcassonne',
        suggestedBy: 'max',
        voterIds: ['max'],
      );
      final repository = FakeGameProposalRepository(
        existing: [catan, carcassonne],
      );
      final usecases = GameProposalUsecases(repository);

      await usecases.proposeGame(
        eventId: 'e1',
        userId: 'alex',
        name: 'Heroquest',
      );

      expect(repository.addProposalCalls, 1);
    });

    test('lehnt ein Duplikat ab, auch bei anderer Gross-/Kleinschreibung', () async {
      const catan = GameProposal(
        id: '1',
        name: 'Catan',
        suggestedBy: 'max',
        voterIds: ['max'],
      );
      final repository = FakeGameProposalRepository(existing: [catan]);
      final usecases = GameProposalUsecases(repository);

      await expectLater(
        usecases.proposeGame(eventId: 'e1', userId: 'alex', name: 'cAtAn'),
        throwsA(isA<GameProposalException>()),
      );
      expect(repository.addProposalCalls, 0);
    });
  });
}