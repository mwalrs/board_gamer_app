import 'package:flutter_test/flutter_test.dart';
import 'package:board_gamer_app/domain/entities/delay_notice_display.dart';

void main() {
  group('DelayNoticeDisplay', () {
    test('should create a DelayNoticeDisplay with all properties', () {
      const notice = DelayNoticeDisplay(
        id: 'notice_123',
        senderId: 'user_123',
        delayMinutes: 20,
      );

      expect(notice.id, 'notice_123');
      expect(notice.senderId, 'user_123');
      expect(notice.delayMinutes, 20);
    });
  });
}