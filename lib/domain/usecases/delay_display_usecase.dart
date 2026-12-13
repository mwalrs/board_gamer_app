import '../entities/delay_notice_display.dart';
import '../repositories/delay_notice_repository.dart';

class DelayDisplayUseCase {
  final DelayNoticeRepository _repository;

  DelayDisplayUseCase(this._repository);

  Future<List<DelayNoticeDisplay>> execute(String eventId) async {
    return await _repository.getDelayNoticesForEvent(eventId);
  }
}
