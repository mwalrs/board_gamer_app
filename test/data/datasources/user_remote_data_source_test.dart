import 'package:board_gamer_app/data/datasources/user_remote_data_source.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockFirestore extends Mock implements FirebaseFirestore {}

// Firestore types are sealed; mocking them is the accepted way to unit test.
// ignore: subtype_of_sealed_class
class MockCollection extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockDocument extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class MockSnapshot extends Mock
    implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  late MockSnapshot snapshot;
  late MockDocument document;
  late UserRemoteDataSource dataSource;

  setUp(() {
    final firestore = MockFirestore();
    final collection = MockCollection();
    document = MockDocument();
    snapshot = MockSnapshot();

    when(() => firestore.collection('users')).thenReturn(collection);
    when(() => collection.doc(any())).thenReturn(document);
    when(() => document.get()).thenAnswer((_) async => snapshot);
    when(() => snapshot.id).thenReturn('uid_1');

    dataSource = UserRemoteDataSource(firestore: firestore);
  });

  group('UserRemoteDataSource.getUser', () {
    test('returns the user with the document id when it exists', () async {
      when(() => snapshot.data()).thenReturn({'username': 'Alex'});

      final user = await dataSource.getUser('uid_1');

      expect(user, isNotNull);
      expect(user!.id, 'uid_1');
      expect(user.username, 'Alex');
    });

    test('returns null when the document does not exist', () async {
      when(() => snapshot.data()).thenReturn(null);

      expect(await dataSource.getUser('uid_1'), isNull);
    });
  });
}
