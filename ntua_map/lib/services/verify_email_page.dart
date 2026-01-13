import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_service.dart';
import 'profile_service.dart';

const Color backgroundColor = Color(0xFFEBD9D6);
const Color cardColor = Colors.white;
const Color buttonColor = Colors.black;
const Color textColor = Colors.black;

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  bool isSending = false;
  bool isChecking = false;

  String? infoMessage;
  String? errorMessage;

  final AuthService authService = AuthService();

  Future<void> resendVerification() async {
    setState(() {
      isSending = true;
      infoMessage = null;
      errorMessage = null;
    });

    try {
      final user = authService.currentUser;

      // ✅ Αν δεν υπάρχει user -> πρέπει να κάνει login
      if (user == null) {
        setState(() => errorMessage = "Δεν υπάρχει ενεργός χρήστης. Κάντε login ξανά.");
        return;
      }

      // ✅ Send verification
      if (!user.emailVerified) {
        await user.sendEmailVerification();
      }

      setState(() => infoMessage = "Στάλθηκε ξανά email επιβεβαίωσης.");
    } on FirebaseAuthException catch (e) {
      setState(() => errorMessage = e.message ?? "Σφάλμα αποστολής email.");
    } catch (e) {
      setState(() => errorMessage = "Άγνωστο σφάλμα: $e");
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  Future<void> checkVerifiedAndContinue() async {
    setState(() {
      isChecking = true;
      infoMessage = null;
      errorMessage = null;
    });

    try {
      final refreshedUser = await authService.reloadAndGetUser();

      if (refreshedUser == null) {
        setState(() => errorMessage = "Δεν υπάρχει ενεργός χρήστης. Κάντε login ξανά.");
        return;
      }

      if (refreshedUser.emailVerified) {
        // ✅ Γράφουμε profile ΜΟΝΟ ΜΕΤΑ το verify (safe για rules)
        final name = refreshedUser.displayName?.trim() ?? '';
        if (name.isNotEmpty) {
	  try {
	    await ProfileService().updateMyProfile({'name': name});
	  } catch (_) {
	    // ✅ Αν για κάποιο λόγο αποτύχει το write (rules/latency), συνεχίζουμε κανονικά
	  }
	}


        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/map');
        return;
      }

      setState(() => errorMessage = "Ακόμα δεν έχει επιβεβαιωθεί. Δοκιμάστε ξανά.");
    } catch (e) {
      setState(() => errorMessage = "Άγνωστο σφάλμα: $e");
    } finally {
      if (mounted) setState(() => isChecking = false);
    }
  }

  Future<void> backToLogin() async {
    await authService.signOut();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    final emailArg = ModalRoute.of(context)?.settings.arguments;
    final emailText = (emailArg is String && emailArg.isNotEmpty)
        ? emailArg
        : (authService.currentUser?.email ?? "");

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Verify your email",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  "Στείλαμε email επιβεβαίωσης${emailText.isNotEmpty ? " στο:\n$emailText" : "."}\n\nΆνοιξε το link και μετά πάτα “I verified”.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: textColor),
                ),
                const SizedBox(height: 16),

                if (infoMessage != null) ...[
                  Text(infoMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                ],
                if (errorMessage != null) ...[
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                ],

                // ✅ I verified
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isChecking ? null : checkVerifiedAndContinue,
                    child: isChecking
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "I verified",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
                const SizedBox(height: 10),

                // ✅ Resend
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: isSending ? null : resendVerification,
                    child: isSending
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.2),
                          )
                        : const Text("Resend email"),
                  ),
                ),

                const SizedBox(height: 8),
                TextButton(
                  onPressed: backToLogin,
                  child: const Text(
                    "Back to Login",
                    style: TextStyle(color: textColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

