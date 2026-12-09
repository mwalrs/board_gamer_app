import '../../domain/entities/game_proposal.dart';

class GameProposalModel extends GameProposal {
  const GameProposalModel({
    required super.id,
    required super.name,
    required super.suggestedBy,
    required super.voterIds,
  });

  factory GameProposalModel.fromFirestore(Map<String, dynamic> data, String id) {
    final rawVoterIds = data['voterIds'] as List<dynamic>? ?? [];

    return GameProposalModel(
      id: id,
      name: data['name'] as String? ?? '',
      suggestedBy: data['suggestedBy'] as String? ?? '',
      voterIds: rawVoterIds.map((e) => e as String).toList(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'suggestedBy': suggestedBy,
      'voterIds': voterIds,
    };
  }
}