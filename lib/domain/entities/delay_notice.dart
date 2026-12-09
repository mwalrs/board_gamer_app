class DelayNotice {
  final String id;
  final String eventId;
  final String senderId;
  final int delayMinutes;

  const DelayNotice({
    required this.id,
    required this.eventId,
    required this.senderId,
    required this.delayMinutes,
  });
}