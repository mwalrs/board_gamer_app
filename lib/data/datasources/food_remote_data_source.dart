import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/exceptions/food_exceptions.dart';
import '../models/food_order_model.dart';
import '../models/food_vote_model.dart';
import '../models/restaurant_model.dart';
import 'auth_remote_data_source.dart';

class FoodRemoteDataSource {
  final FirebaseFirestore Function() _firestoreProvider;
  final AuthRemoteDataSource Function() _authProvider;
  FirebaseFirestore? _cachedFirestore;
  AuthRemoteDataSource? _cachedAuth;

  FoodRemoteDataSource({
    FirebaseFirestore? firestore,
    AuthRemoteDataSource? authRemoteDataSource,
  })  : _firestoreProvider = (() => firestore ?? FirebaseFirestore.instance),
        _authProvider =
            (() => authRemoteDataSource ?? AuthRemoteDataSource());

  FirebaseFirestore get _db => _cachedFirestore ??= _firestoreProvider();

  AuthRemoteDataSource get _auth => _cachedAuth ??= _authProvider();

  DocumentReference<Map<String, dynamic>> _eventDoc(String eventId) {
    return _db.collection('events').doc(eventId);
  }

  CollectionReference<Map<String, dynamic>> _votesCollection(String eventId) {
    return _eventDoc(eventId).collection('food_votes');
  }

  CollectionReference<Map<String, dynamic>> _restaurantCollection(
      String eventId) {
    return _eventDoc(eventId).collection('restaurant');
  }

  CollectionReference<Map<String, dynamic>> _ordersCollection(String eventId) {
    return _eventDoc(eventId).collection('food_orders');
  }

  Future<void> saveVote({
    required String eventId,
    required FoodVoteModel vote,
  }) async {
    final user = await _auth.ensureSignedIn();

    final data = vote.toFirestore()..['id'] = user.uid;
    await _votesCollection(eventId)
        .doc(user.uid)
        .set(data);
  }

  Future<List<FoodVoteModel>> fetchVotes(String eventId) async {
    await _auth.ensureSignedIn();
    final snapshot = await _votesCollection(eventId).get();
    return snapshot.docs
        .map((doc) => FoodVoteModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Stream<List<FoodVoteModel>> watchVotes(String eventId) async* {
    await _auth.ensureSignedIn();
    yield* _votesCollection(eventId).snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => FoodVoteModel.fromFirestore(doc.data(), doc.id))
          .toList(),
    );
  }

  Future<String> fetchFoodStatus(String eventId) async {
    await _auth.ensureSignedIn();
    final doc = await _eventDoc(eventId).get();
    final status = doc.data()?['foodStatus'] as String?;
    return (status == null || status.isEmpty) ? 'pending' : status;
  }

  Stream<String> watchFoodStatus(String eventId) async* {
    await _auth.ensureSignedIn();
    yield* _eventDoc(eventId).snapshots().map((doc) {
      final status = doc.data()?['foodStatus'] as String?;
      return (status == null || status.isEmpty) ? 'pending' : status;
    });
  }

  Future<void> saveRestaurantAndStatus({
    required String eventId,
    required RestaurantModel restaurant,
    required String newFoodStatus,
  }) async {
    await _auth.ensureSignedIn();
    final eventRef = _eventDoc(eventId);
    final restaurantRef = _restaurantCollection(eventId).doc(restaurant.id);

    await _db.runTransaction((transaction) async {
      final eventSnapshot = await transaction.get(eventRef);
      final currentStatus = eventSnapshot.data()?['foodStatus'] as String?;

      if (currentStatus == 'completed') {
        throw const OrderAlreadyCompletedException();
      }

      transaction.set(restaurantRef, restaurant.toFirestore());
      transaction.set(
        eventRef,
        {'foodStatus': newFoodStatus},
        SetOptions(merge: true),
      );
    });
  }

  Future<RestaurantModel?> fetchRestaurant(String eventId) async {
    await _auth.ensureSignedIn();
    final snapshot = await _restaurantCollection(eventId).limit(1).get();
    if (snapshot.docs.isEmpty) return null;
    final doc = snapshot.docs.first;
    return RestaurantModel.fromFirestore(doc.data(), doc.id);
  }

  Future<void> saveOrder({
    required String eventId,
    required FoodOrderModel order,
  }) async {
    final user = await _auth.ensureSignedIn();
    final eventRef = _eventDoc(eventId);
    final orderRef = _ordersCollection(eventId).doc(user.uid);

    await _db.runTransaction((transaction) async {
      final eventSnapshot = await transaction.get(eventRef);
      final currentStatus =
          eventSnapshot.data()?['foodStatus'] as String? ?? 'pending';

      if (currentStatus == 'completed') {
        throw const OrderAlreadyCompletedException();
      }
      if (currentStatus != 'in_progress') {
        throw const OrderPhaseNotOpenException();
      }

      transaction.set(orderRef, order.toFirestore());
    });
  }

  Future<List<FoodOrderModel>> fetchOrders(String eventId) async {
    await _auth.ensureSignedIn();
    final snapshot = await _ordersCollection(eventId).get();
    return snapshot.docs
        .map((doc) => FoodOrderModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Stream<List<FoodOrderModel>> watchOrders(String eventId) async* {
    await _auth.ensureSignedIn();
    yield* _ordersCollection(eventId).snapshots().map(
          (snapshot) => snapshot.docs
          .map((doc) => FoodOrderModel.fromFirestore(doc.data(), doc.id))
          .toList(),
    );
  }

  Future<void> completeGroupOrder(String eventId) async {
    await _auth.ensureSignedIn();
    final eventRef = _eventDoc(eventId);

    await _db.runTransaction((transaction) async {
      final eventSnapshot = await transaction.get(eventRef);
      final currentStatus = eventSnapshot.data()?['foodStatus'] as String?;

      if (currentStatus == 'completed') {
        throw const OrderAlreadyCompletedException();
      }

      transaction.set(
        eventRef,
        {'foodStatus': 'completed'},
        SetOptions(merge: true),
      );
    });
  }
}
