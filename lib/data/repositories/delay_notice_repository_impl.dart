import '../../domain/entities/delay_notice.dart';
import '../../domain/entities/delay_notice_display.dart';
import '../../domain/repositories/delay_notice_repository.dart';
import '../datasources/delay_notice_remote_data_source.dart';
import '../models/delay_notice_submit_model.dart';

class DelayNoticeRepositoryImpl implements DelayNoticeRepository {
  final DelayNoticeRemoteDataSource _remoteDataSource;

  DelayNoticeRepositoryImpl(this._remoteDataSource);

  @override
  Future<void> saveDelayNotice(DelayNotice notice) async {
    final noticeModel = DelayNoticeSubmitModel(
      id: notice.id,
      eventId: notice.eventId,
      senderId: notice.senderId,
      delayMinutes: notice.delayMinutes,
    );

    await _remoteDataSource.saveDelayNotice(noticeModel);
  }

  @override
  Future<List<DelayNoticeDisplay>> getDelayNoticesForEvent(
      String eventId,
      ) {
    return _remoteDataSource.fetchDelayNotices(eventId);
  }
}