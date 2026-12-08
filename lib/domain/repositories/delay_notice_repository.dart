import '../entities/delay_notice.dart';
import '../entities/delay_notice_display.dart';

abstract class DelayNoticeRepository {
  Future<void> saveDelayNotice(DelayNotice notice);

  Future<List<DelayNoticeDisplay>> getDelayNoticesForEvent(
      String eventId,
      );
}