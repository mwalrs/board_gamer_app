import 'package:board_gamer_app/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserRemoteDataSource {
  final FirebaseFirestore _firestore;

  UserRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _userCollection {
    return _firestore.collection('users');
  }

  Future<UserModel?> getUser(String id) async {
    final snapshot = await _userCollection.where('id', isEqualTo: id).get();

    return snapshot.docs
        .map((doc) => UserModel.fromFirestore(doc.data()))
        .firstOrNull;
  }
}
