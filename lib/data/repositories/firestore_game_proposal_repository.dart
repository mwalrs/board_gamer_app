import 'package:cloud_firestore/cloud_firestore.dart'; //Firestore API

import '../../domain/entities/game_proposal.dart';
import '../../domain/repositories/game_proposal_repository.dart';
import '../models/game_proposal_model.dart';

class FirestoreGameProposalRepository implements GameProposalRepository {
  final FirebaseFirestore firestore;

  FirestoreGameProposalRepository(this.firestore);

  CollectionReference<Map<String, dynamic>> _proposals(String eventId) =>
      firestore.collection('events').doc(eventId).collection('game_proposals');

  @override
  Future<List<GameProposal>> getProposals(String eventId) async {
    final snapshot = await _proposals(eventId).get();
    return snapshot.docs
        .map((doc) => GameProposalModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  @override
  Future<void> addProposal(
    String eventId, {
  required String name,
  required String suggestedBy,
  required List<String> voterIds,
  }) async {
    final docRef = _proposals(eventId).doc();  //fixed: docRef.id statt NULL

    final model = GameProposalModel(
      id: docRef.id,
      name: name,
      suggestedBy: suggestedBy,
      voterIds: voterIds,
    );

    await docRef.set(model.toFirestore());
  }

  //Firestore
  @override
  Future<void> addVote(
      String eventId,
      String proposalId, {
        required String userId,
      }) async {
    await _proposals(eventId).doc(proposalId).update({
      'voterIds': FieldValue.arrayUnion([userId]),
    });
  }

    @override
    Future<void> setSelectedGame(
      String eventId, {
        required String gameName,
    }) async {
      await firestore.collection('events').doc(eventId).set({
        'selectedGame': gameName, 'selectedGameVoting': 'completed',
      }, SetOptions(merge: true));
    }
  }
