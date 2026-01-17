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

  /// Μόνο available chests (για το UI του roadmap)
  Stream<QuerySnapshot<Map<String, dynamic>>> streamAvailableChests() {
    final ref = _rewardsRef();
    if (ref == null) return const Stream.empty();

    return ref
        .where('type', isEqualTo: 'chest')
        .where('status', isEqualTo: 'available')
        .snapshots();
  }

  /// Claim chest (transaction-safe)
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

  // -------------------- BROADCAST CHEST LOGIC --------------------

  static const Set<String> allowedKeys = {
    'after2',
    'after4',
    'after5',
    'after6',
    'after8',
  };

  /// Το μόνο “source of truth” για anti-dup είναι το users.lastChestSeq.
  /// Δεν γράφουμε broadcastSeq μέσα στα rewards.
  ///
  /// Επιστρέφει:
  /// - didUpdate: true αν όντως άνοιξε/έκανε available κάποιο chest για τον user
  /// - chestKey: ποιο chestKey άνοιξε
  Future<({bool didUpdate, String? chestKey})>
  ensureChestAvailableFromBroadcast({required int seq, required int xp}) async {
    final uid = _uid;
    if (uid == null) return (didUpdate: false, chestKey: null);

    final userRef = _db.collection('users').doc(uid);

    return _db.runTransaction((tx) async {
      final userSnap = await tx.get(userRef);
      final userData = userSnap.data() ?? {};

      final int currentSemester = (userData['currentSemester'] is int)
          ? userData['currentSemester'] as int
          : 1;

      // Αν δεν έχουμε semester, δεν κάνουμε τίποτα
      if (currentSemester <= 1) {
        return (didUpdate: false, chestKey: null);
      }

      final prevSem = currentSemester - 1;
      final targetKey = 'after$prevSem';

      if (!allowedKeys.contains(targetKey)) {
        // π.χ. after1/after3/after7/after9 δεν υπάρχουν σαν chests στο roadmap
        return (didUpdate: false, chestKey: null);
      }

      final int lastSeq = (userData['lastChestSeq'] is int)
          ? userData['lastChestSeq'] as int
          : -1;

      // idempotent guard
      if (seq <= lastSeq) {
        return (didUpdate: false, chestKey: null);
      }

      final rewardsRef = userRef.collection('rewards');
      final rewardDocRef = rewardsRef.doc(
        'chest_$targetKey',
      ); // 1 doc ανά chestKey

      // (προαιρετικό) διάβασε υπάρχουσα κατάσταση
      final rewardSnap = await tx.get(rewardDocRef);
      final rewardData = rewardSnap.data() ?? {};

      // Αν είναι ήδη available, εμείς πάλι περνάμε το lastChestSeq για να μην ξανατρέχει.
      // Αλλά το “didUpdate” να είναι false; εδώ επιλέγω true μόνο αν κάνουμε αλλαγή.
      final String prevStatus = (rewardData['status'] as String?) ?? 'locked';
      final bool willChangeToAvailable = prevStatus != 'available';

      // Κάνε available (δεν μας πειράζει αν δεν υπάρχει doc, θα δημιουργηθεί)
      tx.set(rewardDocRef, {
        'type': 'chest',
        'chestKey': targetKey,
        'xp': xp,
        'status': 'available',
        'availableAt': FieldValue.serverTimestamp(),
        'claimedAt': null,
      }, SetOptions(merge: true));

      // Update user guard + προαιρετικά lastChestKey
      tx.set(userRef, {
        'lastChestSeq': seq,
        'lastChestKey': targetKey,
      }, SetOptions(merge: true));

      return (didUpdate: willChangeToAvailable, chestKey: targetKey);
    });
  }

  /// Μικρό helper για να διαβάζουμε broadcast doc.
  Future<({bool active, int seq, String message})?>
  fetchChestBroadcast() async {
    final snap = await _db
        .collection('broadcasts')
        .doc('chest_available')
        .get();
    if (!snap.exists) return null;

    final data = snap.data();
    if (data == null) return null;

    final active = data['active'] == true;
    final seq = (data['seq'] is int) ? data['seq'] as int : -1;
    final msg = (data['message'] as String?) ?? 'Time to check for chest!';
    return (active: active, seq: seq, message: msg);
  }
}
