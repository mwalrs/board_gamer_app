import 'package:board_gamer_app/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserRemoteDataSource {
  final FirebaseFirestore _firestore;

  UserRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _userCollection {
    return _firestore.collection('users');
  }

  /// Loads the user document whose id is the Firebase Auth [uid].
  Future<UserModel?> getUser(String uid) async {
    final doc = await _userCollection.doc(uid).get();
    final data = doc.data();

    if (data == null) {
      return null;
    }

    return UserModel.fromFirestore(data, doc.id);
  }
}
