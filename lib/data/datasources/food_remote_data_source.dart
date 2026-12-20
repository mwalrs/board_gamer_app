import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/task_status.dart';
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

  Future<TaskStatus> fetchFoodStatus(String eventId) async {
    await _auth.ensureSignedIn();
    final doc = await _eventDoc(eventId).get();
    return TaskStatus.fromKey(doc.data()?['foodStatus'] as String?);
  }

  Stream<TaskStatus> watchFoodStatus(String eventId) async* {
    await _auth.ensureSignedIn();
    yield* _eventDoc(eventId).snapshots().map(
          (doc) => TaskStatus.fromKey(doc.data()?['foodStatus'] as String?),
        );
  }

  Future<void> saveRestaurantAndStatus({
    required String eventId,
    required RestaurantModel restaurant,
    required TaskStatus newFoodStatus,
  }) async {
    await _auth.ensureSignedIn();
    final eventRef = _eventDoc(eventId);
    final restaurantRef = _restaurantCollection(eventId).doc(restaurant.id);

    await _db.runTransaction((transaction) async {
      final eventSnapshot = await transaction.get(eventRef);
      final currentStatus = TaskStatus.fromKey(
        eventSnapshot.data()?['foodStatus'] as String?,
      );

      if (currentStatus == TaskStatus.completed) {
        throw const OrderAlreadyCompletedException();
      }

      transaction.set(restaurantRef, restaurant.toFirestore());
      transaction.set(
        eventRef,
        {'foodStatus': newFoodStatus.key},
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

  Future<FoodOrderModel> saveOrder({
    required String eventId,
    required FoodOrderModel order,
  }) async {
    final user = await _auth.ensureSignedIn();
    final eventRef = _eventDoc(eventId);
    final orderRef = _ordersCollection(eventId).doc(user.uid);
    final persistedOrder = FoodOrderModel(
      id: user.uid,
      userName: order.userName,
      items: order.items,
      totalPrice: order.totalPrice,
    );

    await _db.runTransaction((transaction) async {
      final eventSnapshot = await transaction.get(eventRef);
      final currentStatus = TaskStatus.fromKey(
        eventSnapshot.data()?['foodStatus'] as String?,
      );

      if (currentStatus == TaskStatus.completed) {
        throw const OrderAlreadyCompletedException(
          'Die Bestellung wurde bereits abgeschlossen. Änderungen sind nicht mehr möglich.',
        );
      }
      if (currentStatus != TaskStatus.inProgress) {
        throw const OrderPhaseNotOpenException();
      }

      transaction.set(orderRef, persistedOrder.toFirestore());
    });

    return persistedOrder;
  }

  Future<FoodOrderModel?> fetchOrderForCurrentUser(String eventId) async {
    final user = await _auth.ensureSignedIn();
    final doc = await _ordersCollection(eventId).doc(user.uid).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return FoodOrderModel.fromFirestore(data, doc.id);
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
      final currentStatus = TaskStatus.fromKey(
        eventSnapshot.data()?['foodStatus'] as String?,
      );

      if (currentStatus == TaskStatus.completed) {
        throw const OrderAlreadyCompletedException();
      }
      if (currentStatus != TaskStatus.inProgress) {
        throw const OrderPhaseNotOpenException(
          'Bitte lege zuerst ein Restaurant fest, bevor die Sammelbestellung abgeschlossen wird.',
        );
      }

      transaction.set(
        eventRef,
        {'foodStatus': TaskStatus.completed.key},
        SetOptions(merge: true),
      );
    });
  }
}
