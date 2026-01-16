import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'services/auth_service.dart';

// Χρώματα από το Figma
const Color backgroundColor = Color(0xFFEBD9D6);
const Color cardColor = Colors.white;
const Color buttonColor = Colors.black;
const Color textColor = Colors.black;

enum AuthView { login, signup, reset }

class LoginPage extends StatefulWidget {
  // ✅ Για να μπορούμε να ανοίγουμε σε signup/reset αν το θέλουμε (π.χ. μετά από delete)
  final AuthView initialView;

  const LoginPage({
    super.key,
    this.initialView = AuthView.login,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  AuthView view = AuthView.login;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController resetEmailController = TextEditingController();

  String? errorMessage;
  bool isLoading = false;
  bool _obscurePassword = true; // 👁 show/hide password

  @override
  void initState() {
    super.initState();
    // Ξεκίνα από είτε login είτε signup είτε reset
    view = widget.initialView;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    usernameController.dispose();
    resetEmailController.dispose();
    super.dispose();
  }

  Future<void> handleLoginOrSignup() async {
    setState(() {
      errorMessage = null;
      isLoading = true;
    });

    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final username = usernameController.text.trim();

    try {
      // ✅ πάντα AuthService (ίδιο FirebaseAuth.instanceFor app)
      final authService = AuthService();

      if (view == AuthView.login) {
        await authService.signIn(email: email, password: password);

        // ✅ Μετά από επιτυχημένο login πήγαινε στον χάρτη.
        // Το gating για verified email γίνεται κεντρικά από το AuthGate στα protected routes.
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/map');
      } else if (view == AuthView.signup) {
        if (username.isEmpty) {
          setState(() => errorMessage = "Παρακαλώ συμπληρώστε Username.");
          return;
        }

        if (email.isEmpty) {
          setState(() => errorMessage = "Παρακαλώ συμπληρώστε email.");
          return;
        }

        if (password.isEmpty) {
          setState(() => errorMessage = "Παρακαλώ συμπληρώστε κωδικό.");
          return;
        }

        await authService.signUp(email: email, password: password);

        final user = authService.currentUser;
        if (user == null) {
          setState(() => errorMessage = "Signup failed. Try again.");
          return;
        }

        // ✅ κρατάμε το displayName στο Auth user
        await user.updateDisplayName(username);

        // ✅ ΔΕΝ γράφουμε profile στο signup.
        // Το profile θα γραφτεί ΜΟΝΟ αφού επιβεβαιωθεί το email (στο VerifyEmailPage).

        // ✅ Στείλε verification email
        if (!user.emailVerified) {
          await user.sendEmailVerification();
        }

        // ✅ Πήγαινε verify page (ΔΕΝ πάμε map)
        if (!mounted) return;
        Navigator.pushReplacementNamed(
          context,
          '/verify-email',
          arguments: user.email ?? email,
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() => errorMessage = e.message);
    } catch (e) {
      setState(() => errorMessage = "Άγνωστο σφάλμα: $e");
      // ignore: avoid_print
      print("Auth error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> handleResetPassword() async {
    setState(() {
      errorMessage = null;
      isLoading = true;
    });

    final email = resetEmailController.text.trim();

    try {
      await AuthService().resetPassword(email: email);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Στάλθηκε email επαναφοράς κωδικού!")),
        );
        setState(() {
          view = AuthView.login; // πίσω στο login
        });
      }
    } on FirebaseAuthException catch (e) {
      setState(() => errorMessage = e.message);
    } catch (e) {
      setState(() => errorMessage = "Άγνωστο σφάλμα: $e");
      // ignore: avoid_print
      print("Reset error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // ---------- UI helpers ----------
  String get titleText {
    switch (view) {
      case AuthView.login:
        return "Log in";
      case AuthView.signup:
        return "Sign up";
      case AuthView.reset:
        return "Reset Password";
    }
  }

  String get mainButtonText {
    switch (view) {
      case AuthView.login:
        return "Login";
      case AuthView.signup:
        return "Sign up";
      case AuthView.reset:
        return "Send Link For Password Reset";
    }
  }

  bool get showBackArrow => view != AuthView.login;

  double get cardWidth => view == AuthView.reset ? 340 : 380;
  EdgeInsets get cardPadding => view == AuthView.reset
      ? const EdgeInsets.symmetric(horizontal: 20, vertical: 22)
      : const EdgeInsets.all(24);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top row (back + title)
                SizedBox(
                  width: cardWidth,
                  child: Row(
                    children: [
                      if (showBackArrow)
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: textColor),
                          onPressed: () {
                            setState(() {
                              view = AuthView.login;
                              errorMessage = null;
                            });
                          },
                        )
                      else
                        const SizedBox(width: 48),
                      Expanded(
                        child: Text(
                          titleText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Card
                Container(
                  width: cardWidth,
                  padding: cardPadding,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(
                        view == AuthView.reset ? 14 : 18),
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
                      // Error message
                      if (errorMessage != null) ...[
                        Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Fields based on view
                      if (view == AuthView.signup) ...[
                        TextField(
                          controller: usernameController,
                          decoration: const InputDecoration(
                            labelText: "Username",
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      if (view == AuthView.reset) ...[
                        TextField(
                          controller: resetEmailController,
                          decoration: const InputDecoration(
                            labelText: "Academic email (@mail.ntua.gr)",
                          ),
                        ),
                        const SizedBox(height: 12),
                      ] else ...[
                        TextField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            labelText: "Academic email (@mail.ntua.gr)",
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: "Password",
                            suffixIcon: IconButton(
                              tooltip:
                                  _obscurePassword ? 'Show' : 'Hide',
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      const SizedBox(height: 10),

                      // Main button
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: isLoading
                              ? null
                              : () {
                                  if (view == AuthView.reset) {
                                    handleResetPassword();
                                  } else {
                                    handleLoginOrSignup();
                                  }
                                },
                          child: isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  mainButtonText,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Bottom links
                      if (view == AuthView.login) ...[
                        TextButton(
                          onPressed: () {
                            setState(() {
                              view = AuthView.reset;
                              errorMessage = null;
                            });
                          },
                          child: const Text(
                            "Forgot password?",
                            style: TextStyle(color: textColor),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              view = AuthView.signup;
                              errorMessage = null;
                            });
                          },
                          child: const Text(
                            "Don't have an account? Sign up",
                            style: TextStyle(color: textColor),
                          ),
                        ),
                      ] else if (view == AuthView.signup) ...[
                        TextButton(
                          onPressed: () {
                            setState(() {
                              view = AuthView.login;
                              errorMessage = null;
                            });
                          },
                          child: const Text(
                            "Already have an account? Login",
                            style: TextStyle(color: textColor),
                          ),
                        ),
                      ],
                    ],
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

