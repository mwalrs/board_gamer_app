import 'package:board_gamer_app/domain/entities/delay_notice_display.dart';

class DelayNoticeDisplayModel extends DelayNoticeDisplay {
  const DelayNoticeDisplayModel({
    required super.id,
    required super.senderId,
    required super.delayMinutes,
  });

  factory DelayNoticeDisplayModel.fromFirestore(
      Map<String, dynamic> data,
      String id,
      ) {
    return DelayNoticeDisplayModel(
      id: id,
      senderId: data['senderId'] as String? ?? '',
      delayMinutes: (data['delayMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}