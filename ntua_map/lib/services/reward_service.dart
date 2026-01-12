import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_service.dart';

class RewardService {
  final FirebaseFirestore _db = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
  );

  String? get _uid => AuthService().currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? _rewardsRef() {
    final uid = _uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('rewards');
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamAvailableChests() {
    final ref = _rewardsRef();
    if (ref == null) return const Stream.empty();
    return ref
        .where('type', isEqualTo: 'chest')
        .where('status', isEqualTo: 'available')
        .snapshots();
  }

  Future<void> createDebugChest({required String chestKey, int xp = 50}) async {
    final ref = _rewardsRef();
    if (ref == null) return;

    await ref.add({
      'type': 'chest',
      'status': 'available',
      'availableAt': FieldValue.serverTimestamp(),
      'claimedAt': null,
      'xp': xp,
      'chestKey': chestKey,
    });
  }

  Future<Map<String, dynamic>?> claimChest(String rewardId) async {
    final uid = _uid;
    if (uid == null) return null;

    final docRef = _db
        .collection('users')
        .doc(uid)
        .collection('rewards')
        .doc(rewardId);

    return _db.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists) return null;

      final data = snap.data()!;
      if (data['status'] == 'claimed') return null;

      tx.update(docRef, {
        'status': 'claimed',
        'claimedAt': FieldValue.serverTimestamp(),
      });

      return data;
    });
  }

  // ✅ ΒΑΛΤΟ ΜΕΣΑ ΣΤΗΝ CLASS
  Future<void> upsertBroadcastChest({
    required String chestKey,
    required int broadcastSeq,
    int xp = 50,
  }) async {
    final ref = _rewardsRef();
    if (ref == null) return;

    final docRef = ref.doc('chest_$chestKey');

    await docRef.set({
      'type': 'chest',
      'status': 'available',
      'availableAt': FieldValue.serverTimestamp(),
      'claimedAt': null,
      'xp': xp,
      'chestKey': chestKey,
      'broadcastSeq': broadcastSeq,
    }, SetOptions(merge: true));
  }
}
