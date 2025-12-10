import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart'; // χρειάζεται για Firebase.app('authApp')

class AuthService {
  // Χρησιμοποιούμε το secondary Firebase app με όνομα 'authApp'
  // ώστε να κάνουμε auth στο δικό σου Firebase project.
  final FirebaseAuth _auth = FirebaseAuth.instanceFor(
    app: Firebase.app('authApp'),
  );

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // --- SIGN IN (Login) ---
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // --- SIGN UP (Εγγραφή) ---
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // --- SIGN OUT (Αποσύνδεση) ---
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // --- RESET PASSWORD (Επαναφορά κωδικού) ---
  Future<void> resetPassword({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // =========================
  // Reauth (απαραίτητο για password/delete)
  // =========================
  Future<void> reauthenticateWithPassword(String currentPassword) async {
    final user = currentUser;
    final email = user?.email;

    if (user == null || email == null) {
      throw FirebaseAuthException(
        code: "no-user",
        message: "No user logged in.",
      );
    }

    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);
  }

  // =========================
  // Change Password
  // =========================
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "no-user",
        message: "No user logged in.",
      );
    }

    await reauthenticateWithPassword(currentPassword);
    await user.updatePassword(newPassword);
  }

  // =========================
  // Delete Account
  // =========================
  Future<void> deleteAccount({
    required String currentPassword,
  }) async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "no-user",
        message: "No user logged in.",
      );
    }

    await reauthenticateWithPassword(currentPassword);
    await user.delete();
  }
}

