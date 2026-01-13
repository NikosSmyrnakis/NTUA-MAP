import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_service.dart';

class ProfileService {
  // Firestore από το secondary app (DEFAULT)
  final FirebaseFirestore _db = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
  );

  // ✅ Added (extra helpers like NotificationService)
  String? get _uid => AuthService().currentUser?.uid;

  // ✅ Added: handy ref to /users/{uid}
  DocumentReference<Map<String, dynamic>>? _myUserRef() {
    final uid = _uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid);
  }

  Future<Map<String, dynamic>?> getMyProfile() async {
    final user = AuthService().currentUser;
    if (user == null) return null;

    final snap = await _db.collection('users').doc(user.uid).get();
    return snap.data();
  }

  /// Update ΜΟΝΟ τα πεδία που δίνεις (partial autosave)
  /// merge:true ώστε να φτιάχνει doc αν δεν υπάρχει.
  Future<void> updateMyProfile(Map<String, dynamic> fields) async {
    final user = AuthService().currentUser;
    if (user == null) return;

    // ✅ IMPORTANT: Αν θες verified-only Firestore rules,
    // τότε μην αφήνεις writes πριν την επιβεβαίωση.
    if (!user.emailVerified) {
      // Αν δεν θες να “πετάει” error, μπορείς αντί για throw να κάνεις return.
      throw Exception("Email not verified. Cannot write profile yet.");
    }

    await _db.collection('users').doc(user.uid).set({
      ...fields,
      'email': user.email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Αν αλλάξει το name, ενημέρωσε και displayName στο Auth
    if (fields.containsKey('name')) {
      await user.updateDisplayName(fields['name'] as String);
    }
  }

  /// Διαγραφή profile doc (χρήσιμο στο delete account)
  Future<void> deleteMyProfileDoc() async {
    final user = AuthService().currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).delete();
  }

  // ---------------------------------------------------------------------------
  // ✅ Added features (patterned after NotificationService)
  // ---------------------------------------------------------------------------

  /// ✅ Stream του profile doc (live updates)
  Stream<DocumentSnapshot<Map<String, dynamic>>> streamMyProfile() {
    final ref = _myUserRef();
    if (ref == null) return const Stream.empty();
    return ref.snapshots();
  }

  /// ✅ Public: read notification toggles from /users/{uid}
  Future<Map<String, bool>> getUserNotifPrefs() async {
    final uid = _uid;
    if (uid == null) {
      return {
        'inappnotifications': false,
        'popupnotifications': false,
        'updatenotifications': false,
      };
    }

    try {
      final doc = await _db.collection('users').doc(uid).get();
      final data = doc.data();

      return {
        'inappnotifications': (data?['inappnotifications'] as bool?) ?? false,
        'popupnotifications': (data?['popupnotifications'] as bool?) ?? false,
        'updatenotifications': (data?['updatenotifications'] as bool?) ?? false,
      };
    } catch (_) {
      return {
        'inappnotifications': false,
        'popupnotifications': false,
        'updatenotifications': false,
      };
    }
  }

  /// ✅ Update notification toggles (partial, merge:true)
  Future<void> updateUserNotifPrefs({
    bool? inApp,
    bool? popup,
    bool? updates,
  }) async {
    final ref = _myUserRef();
    if (ref == null) return;

    final Map<String, dynamic> fields = {};
    if (inApp != null) fields['inappnotifications'] = inApp;
    if (popup != null) fields['popupnotifications'] = popup;
    if (updates != null) fields['updatenotifications'] = updates;

    if (fields.isEmpty) return;

    // ✅ same safety: μην γράφεις αν δεν είναι verified
    final user = AuthService().currentUser;
    if (user == null) return;
    if (!user.emailVerified) {
      throw Exception("Email not verified. Cannot write notif prefs yet.");
    }

    await ref.set({
      ...fields,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

