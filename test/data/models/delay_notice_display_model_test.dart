import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/data/models/delay_notice_display_model.dart';

void main() {
  group('DelayNoticeDisplayModel', () {
    test('should create model from Firestore data', () {
      final model = DelayNoticeDisplayModel.fromFirestore(
        {
          'senderId': 'user_123',
          'delayMinutes': 15,
        },
        'notice_123',
      );

      expect(model.id, 'notice_123');
      expect(model.senderId, 'user_123');
      expect(model.delayMinutes, 15);
    });

    test('should convert numeric delayMinutes to int', () {
      final model = DelayNoticeDisplayModel.fromFirestore(
        {
          'senderId': 'user_123',
          'delayMinutes': 15.0,
        },
        'notice_123',
      );

      expect(model.delayMinutes, 15);
    });

    test('should use default values when Firestore data is incomplete', () {
      final model = DelayNoticeDisplayModel.fromFirestore(
        {},
        'notice_123',
      );

      expect(model.id, 'notice_123');
      expect(model.senderId, '');
      expect(model.delayMinutes, 0);
    });
  });
}