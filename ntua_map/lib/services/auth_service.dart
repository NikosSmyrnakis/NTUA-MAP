import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart'; // <--- Χρειάζεται αυτό

class AuthService {
  // ΑΝΤΙ ΓΙΑ: FirebaseAuth.instance (που παίρνει του Νίκου)
  // ΓΡΑΦΟΥΜΕ ΑΥΤΟ:
  
  final FirebaseAuth _auth = FirebaseAuth.instanceFor(
    app: Firebase.app('authApp'), // <--- Καλούμε το δικό σου app με το όνομα που δώσαμε στο main
  );

  // Ο υπόλοιπος κώδικας μένει ΑΚΡΙΒΩΣ ΙΔΙΟΣ!
  // Όλες οι εντολές (_auth.signIn...) θα γίνονται πλέον στο δικό σου project.

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  // --- 3. SIGN UP (Εγγραφή) ---
  Future<void> signUp({required String email, required String password}) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // --- 4. SIGN OUT (Αποσύνδεση) ---
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- 5. RESET PASSWORD (Επαναφορά κωδικού) ---
  Future<void> resetPassword({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email);
  }
}
