import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/data/models/delay_notice_submit_model.dart';

void main() {
  group('DelayNoticeSubmitModel', () {
    late DelayNoticeSubmitModel model;

    setUp(() {
      model = const DelayNoticeSubmitModel(
        id: 'notice_123',
        eventId: 'event_123',
        senderId: 'user_123',
        delayMinutes: 15,
      );
    });

    test('should create a DelayNoticeSubmitModel', () {
      expect(model.id, 'notice_123');
      expect(model.eventId, 'event_123');
      expect(model.senderId, 'user_123');
      expect(model.delayMinutes, 15);
    });

    test('should convert model to Firestore map', () {
      final result = model.toFirestore();

      expect(result, {
        'id': 'notice_123',
        'eventId': 'event_123',
        'senderId': 'user_123',
        'delayMinutes': 15,
      });
    });
  });
}