import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AuthService {
  // ✅ secondary FirebaseAuth (authApp)
  FirebaseAuth get _auth =>
      FirebaseAuth.instanceFor(app: Firebase.app('authApp'));

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> resetPassword({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // =========================
  // ✅ Reauth (απαραίτητο για password/delete)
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
  // ✅ Change Password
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
  // ✅ Delete Account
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

