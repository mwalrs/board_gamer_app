import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_vote_model.dart';
import '../models/restaurant_model.dart';
import 'auth_remote_data_source.dart';

class FoodRemoteDataSource {
  final FirebaseFirestore _firestore;
  final AuthRemoteDataSource _authRemoteDataSource;

  FoodRemoteDataSource({
    FirebaseFirestore? firestore,
    AuthRemoteDataSource? authRemoteDataSource,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _authRemoteDataSource =
            authRemoteDataSource ?? AuthRemoteDataSource();

  DocumentReference<Map<String, dynamic>> _eventDoc(String eventId) {
    return _firestore.collection('events').doc(eventId);
  }

  CollectionReference<Map<String, dynamic>> _votesCollection(String eventId) {
    return _eventDoc(eventId).collection('food_votes');
  }

  CollectionReference<Map<String, dynamic>> _restaurantCollection(
      String eventId) {
    return _eventDoc(eventId).collection('restaurant');
  }

  Future<void> saveVote({
    required String eventId,
    required FoodVoteModel vote,
  }) async {
    final user = await _authRemoteDataSource.ensureSignedIn();

    final data = vote.toFirestore()..['id'] = user.uid;
    await _votesCollection(eventId)
        .doc(user.uid)
        .set(data);
  }

  Future<List<FoodVoteModel>> fetchVotes(String eventId) async {
    await _authRemoteDataSource.ensureSignedIn();
    final snapshot = await _votesCollection(eventId).get();
    return snapshot.docs
        .map((doc) => FoodVoteModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Stream<List<FoodVoteModel>> watchVotes(String eventId) async* {
    await _authRemoteDataSource.ensureSignedIn();
    yield* _votesCollection(eventId).snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => FoodVoteModel.fromFirestore(doc.data(), doc.id))
          .toList(),
    );
  }

  Future<void> saveRestaurantAndStatus({
    required String eventId,
    required RestaurantModel restaurant,
    required String newFoodStatus,
  }) async {
    await _authRemoteDataSource.ensureSignedIn();
    final batch = _firestore.batch();

    final restaurantRef = _restaurantCollection(eventId).doc(restaurant.id);
    batch.set(restaurantRef, restaurant.toFirestore());

    batch.set(
      _eventDoc(eventId),
      {'foodStatus': newFoodStatus},
      SetOptions(merge: true),
    );

    await batch.commit();
  }

  Future<RestaurantModel?> fetchRestaurant(String eventId) async {
    await _authRemoteDataSource.ensureSignedIn();
    final snapshot = await _restaurantCollection(eventId).limit(1).get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return RestaurantModel.fromFirestore(doc.data(), doc.id);
  }
}
