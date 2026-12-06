import 'package:board_gamer_app/domain/entities/delay_notice.dart';

class DelayNoticeSubmitModel extends DelayNotice {
  const DelayNoticeSubmitModel({
    required super.id,
    required super.eventId,
    required super.senderId,
    required super.delayMinutes,
  });

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'eventId': eventId,
      'senderId': senderId,
      'delayMinutes': delayMinutes,
    };
  }
}