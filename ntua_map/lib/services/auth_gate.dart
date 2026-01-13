import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ✅ Keep all imports relative so you don't depend on the package name.
import 'auth_service.dart';
import '../login_signup_resetP.dart';
import 'verify_email_page.dart';

class AuthGate extends StatelessWidget {
  // ✅ Το protected page που θες να δείξεις (π.χ. MapPage)
  final Widget child;

  // ✅ Θέλουμε verified email για πρόσβαση;
  final bool requireVerified;

  // ✅ Προαιρετικά callbacks για services (start/stop notifications)
  final void Function(User user)? onAccessGranted;
  final VoidCallback? onAccessDenied;

  const AuthGate({
    super.key,
    required this.child,
    this.requireVerified = true,
    this.onAccessGranted,
    this.onAccessDenied,
  });

  // ✅ Helper για redirect χωρίς loops
  void _redirect(BuildContext context, String routeName) {
    final currentName = ModalRoute.of(context)?.settings.name;
    if (currentName == routeName) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      Navigator.pushReplacementNamed(context, routeName);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges,
      builder: (context, snapshot) {
        // ✅ IMPORTANT (Web/Flutter): το auth stream ξεκινά συχνά με waiting + data == null.
        // Αν κάνουμε redirect εδώ, δημιουργείται "loop" πίσω στο login.
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ✅ Αν δεν υπάρχει user -> login
        final user = snapshot.data;
        if (user == null) {
          onAccessDenied?.call();
          _redirect(context, '/login');
          return const LoginPage(); // fallback UI
        }

        // ✅ Κάνουμε reload για να πιάσουμε σωστό emailVerified status
        return FutureBuilder<User?>(
          future: authService.reloadAndGetUser(),
          builder: (context, reloadSnap) {
            if (reloadSnap.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final refreshedUser = reloadSnap.data;

            // ✅ Αν για κάποιο λόγο χάθηκε -> login
            if (refreshedUser == null) {
              onAccessDenied?.call();
              _redirect(context, '/login');
              return const LoginPage();
            }

            // ✅ Αν δεν είναι verified -> verify page
            if (requireVerified && !refreshedUser.emailVerified) {
              onAccessDenied?.call();
              _redirect(context, '/verify-email');
              return const VerifyEmailPage();
            }

            // ✅ OK πρόσβαση
            onAccessGranted?.call(refreshedUser);
            return child;
          },
        );
      },
    );
  }
}

