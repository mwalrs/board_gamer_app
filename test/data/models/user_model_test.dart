import 'package:board_gamer_app/data/models/user_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserModel.fromFirestore', () {
    test('maps all fields from a complete document', () {
      final user = UserModel.fromFirestore({
        'username': 'Alex',
        'email': 'alex@example.com',
        'address': 'Spielstraße 1',
        'zipCode': '12345',
        'city': 'Berlin',
        'host': true,
        'rotationCount': 3,
      }, 'user_1');

      expect(user.id, 'user_1');
      expect(user.username, 'Alex');
      expect(user.email, 'alex@example.com');
      expect(user.address, 'Spielstraße 1');
      expect(user.zipCode, '12345');
      expect(user.city, 'Berlin');
      expect(user.host, isTrue);
      expect(user.rotationCount, 3);
    });

    test('falls back to defaults when fields are missing', () {
      final user = UserModel.fromFirestore({}, 'user_1');

      expect(user.id, 'user_1');
      expect(user.username, isEmpty);
      expect(user.email, isEmpty);
      expect(user.address, isEmpty);
      expect(user.zipCode, isEmpty);
      expect(user.city, isEmpty);
      expect(user.host, isFalse);
      expect(user.rotationCount, 0);
    });

    test('accepts rotationCount stored as double', () {
      final user = UserModel.fromFirestore({'rotationCount': 3.0}, 'user_1');

      expect(user.rotationCount, 3);
    });
  });

  group('UserModel.toEntity', () {
    test('maps all fields to the domain entity', () {
      const model = UserModel(
        id: 'user_1',
        username: 'Alex',
        email: 'alex@example.com',
        address: 'Spielstraße 1',
        zipCode: '12345',
        city: 'Berlin',
        host: true,
        rotationCount: 2,
      );

      final user = model.toEntity();

      expect(user.id, 'user_1');
      expect(user.username, 'Alex');
      expect(user.email, 'alex@example.com');
      expect(user.address, 'Spielstraße 1');
      expect(user.zipCode, '12345');
      expect(user.city, 'Berlin');
      expect(user.host, isTrue);
      expect(user.rotationCount, 2);
    });
  });
}
