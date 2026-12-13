import 'package:cloud_firestore/cloud_firestore.dart';

class UserRemoteDataSource {
  final FirebaseFirestore _firestore;

  UserRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<String> fetchUserDisplayName(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .where('id', isEqualTo: userId)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return 'Unbekannter Teilnehmer';
    }

    return snapshot.docs.first.data()['displayName'] as String?
        ?? 'Unbekannter Teilnehmer';
  }
}