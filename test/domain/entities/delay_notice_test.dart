import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/domain/entities/delay_notice.dart';

void main() {
  group('DelayNotice', () {
    test('should create a DelayNotice with all properties', () {
      const notice = DelayNotice(
        id: 'notice_123',
        eventId: 'event_123',
        senderId: 'user_123',
        delayMinutes: 15,
      );

      expect(notice.id, 'notice_123');
      expect(notice.eventId, 'event_123');
      expect(notice.senderId, 'user_123');
      expect(notice.delayMinutes, 15);
    });
  });
}