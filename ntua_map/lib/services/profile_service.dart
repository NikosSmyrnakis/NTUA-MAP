import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_service.dart';

class ProfileService {
  // Firestore από το secondary app (authApp)
  final FirebaseFirestore _db = FirebaseFirestore.instanceFor(
    app: Firebase.app('authApp'),
  );

  Future<Map<String, dynamic>?> getMyProfile() async {
    final user = AuthService().currentUser;
    if (user == null) return null;

    final snap = await _db.collection('users').doc(user.uid).get();
    return snap.data();
  }

  /// Update ΜΟΝΟ τα πεδία που δίνεις (partial autosave)
  /// Χρησιμοποιεί merge:true ώστε να δημιουργεί doc αν δεν υπάρχει.
  Future<void> updateMyProfile(Map<String, dynamic> fields) async {
    final user = AuthService().currentUser;
    if (user == null) return;

    await _db.collection('users').doc(user.uid).set({
      ...fields,
      'email': user.email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    // Αν αλλάξει το name στο Firestore, ενημέρωσε και το displayName στο Auth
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
}

