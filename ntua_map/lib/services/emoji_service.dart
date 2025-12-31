import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../services/auth_service.dart';

class EmojiService {
  final FirebaseFirestore _db = FirebaseFirestore.instanceFor(
    app: Firebase.app('authApp'),
  );

  String? get _uid => AuthService().currentUser?.uid;

  DocumentReference<Map<String, dynamic>>? _placeLastDoc(String placeId) {
    final uid = _uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('emojiLast').doc(placeId);
  }

  CollectionReference<Map<String, dynamic>>? _placeClicksRef(String placeId) {
    final uid = _uid;
    if (uid == null) return null;
    return _db
        .collection('users')
        .doc(uid)
        .collection('emojiClicks')
        .doc(placeId)
        .collection('clicks');
  }

  bool _isSameLocalDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  /// ✅ Store every click for this place + update last for this place
  Future<void> logEmojiClick({
    required String placeId,
    required int index,
    required String emoji,
  }) async {
    final uid = _uid;
    if (uid == null) return;

    final clicks = _placeClicksRef(placeId);
    final lastDoc = _placeLastDoc(placeId);
    if (clicks == null || lastDoc == null) return;

    // 1) history (per place)
    await clicks.add({
      'index': index,
      'emoji': emoji,
      'createdAt': FieldValue.serverTimestamp(),
      'placeId': placeId, // optional but helpful
    });

    // 2) last selection (per place)
    await lastDoc.set({
      'lastEmojiIndex': index,
      'lastEmoji': emoji,
      'lastEmojiAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// ✅ Load last emoji ONLY if it's today, for this place
  Future<int?> getTodayLastEmojiIndex(String placeId) async {
    final lastDoc = _placeLastDoc(placeId);
    if (lastDoc == null) return null;

    final snap = await lastDoc.get();
    final data = snap.data();
    if (data == null) return null;

    final ts = data['lastEmojiAt'];
    if (ts is! Timestamp) return null;

    if (!_isSameLocalDay(ts.toDate(), DateTime.now())) return null;

    final v = data['lastEmojiIndex'];
    if (v is int) return v;
    if (v is num) return v.toInt();
    return null;
  }

  /// Optional stream version (per place)
  Stream<int?> watchTodayLastEmojiIndex(String placeId) {
    final lastDoc = _placeLastDoc(placeId);
    if (lastDoc == null) return const Stream<int?>.empty();

    return lastDoc.snapshots().map((snap) {
      final data = snap.data();
      if (data == null) return null;

      final ts = data['lastEmojiAt'];
      if (ts is! Timestamp) return null;

      if (!_isSameLocalDay(ts.toDate(), DateTime.now())) return null;

      final v = data['lastEmojiIndex'];
      if (v is int) return v;
      if (v is num) return v.toInt();
      return null;
    });
  }
}
