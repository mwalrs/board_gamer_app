import '../entities/delay_notice.dart';
import '../repositories/delay_notice_repository.dart';

class DelaySubmitUseCase {
  final DelayNoticeRepository _repository;

  DelaySubmitUseCase(this._repository);

  Future<void> execute(DelayNotice notice) async {
    await _repository.saveDelayNotice(notice);
  }
}
