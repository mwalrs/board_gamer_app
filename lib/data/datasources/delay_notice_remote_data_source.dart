import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:board_gamer_app/data/models/delay_notice_submit_model.dart';
import 'package:board_gamer_app/data/models/delay_notice_display_model.dart';

class DelayNoticeRemoteDataSource {
  final FirebaseFirestore _firestore;

  DelayNoticeRemoteDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _delayNoticesCollection {
    return _firestore.collection('delay_notices');
  }

  Future<void> saveDelayNotice(DelayNoticeSubmitModel notice) async {
    await _delayNoticesCollection
        .doc(notice.id)
        .set(notice.toFirestore());
  }

  Future<List<DelayNoticeDisplayModel>> fetchDelayNotices(
      String eventId,
      ) async {
    final snapshot = await _delayNoticesCollection
        .where('eventId', isEqualTo: eventId)
        .get();

    return snapshot.docs
        .map(
          (doc) => DelayNoticeDisplayModel.fromFirestore(
        doc.data(),
        doc.id,
      ),
    )
        .toList();
  }
}