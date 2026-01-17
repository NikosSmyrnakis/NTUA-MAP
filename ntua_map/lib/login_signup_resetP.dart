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

  // ✅ Toggle για εμφάνιση/απόκρυψη password
  bool _obscurePassword = true;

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

        // ✅ Reload για να πιάσουμε σωστό verified status
        final refreshedUser = await authService.reloadAndGetUser();

        if (refreshedUser == null) {
          setState(() => errorMessage = "Κάτι πήγε στραβά. Δοκιμάστε ξανά.");
          return;
        }

        // ✅ Αν δεν είναι verified -> verify page (ΔΕΝ πάμε map)
        if (!refreshedUser.emailVerified) {
          if (!mounted) return;
          Navigator.pushReplacementNamed(
            context,
            '/verify-email',
            arguments: refreshedUser.email ?? email,
          );
          return;
        }

        // ✅ Μετά από επιτυχημένο login (verified) πήγαινε στον χάρτη
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/map');
      } else if (view == AuthView.signup) {
        if (username.isEmpty) {
          setState(() => errorMessage = "Παρακαλώ συμπληρώστε Username.");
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
        return "Send One Time Password";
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
                      // ---------- RESET ----------
                      if (view == AuthView.reset) ...[
                        TextField(
                          controller: resetEmailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: "Academic Email (@mail.ntua.gr)",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // ---------- SIGNUP ----------
                      if (view == AuthView.signup) ...[
                        TextField(
                          controller: usernameController,
                          decoration: const InputDecoration(
                            labelText: "Username",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      // ---------- LOGIN/SIGNUP common ----------
                      if (view != AuthView.reset) ...[
                        TextField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            labelText: "Academic Email (@mail.ntua.gr)",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // ✅ Password με "ματάκι"
                        TextField(
                          controller: passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: "Password",
                            border: const OutlineInputBorder(),
                            isDense: true,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() =>
                                    _obscurePassword = !_obscurePassword);
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: textColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (errorMessage != null) ...[
                        Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Main button
                      SizedBox(
                        width: double.infinity,
                        height: view == AuthView.reset ? 42 : 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: buttonColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                  view == AuthView.reset ? 18 : 12),
                            ),
                          ),
                          onPressed: isLoading
                              ? null
                              : (view == AuthView.reset
                                  ? handleResetPassword
                                  : handleLoginOrSignup),
                          child: isLoading
                              ? const SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  mainButtonText,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize:
                                        view == AuthView.reset ? 12.5 : 14,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Links κάτω από κουμπί (μόνο στο login)
                      if (view == AuthView.login) ...[
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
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
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              view = AuthView.signup;
                              errorMessage = null;
                            });
                          },
                          child: const Text(
                            "Don’t have an account?  Sign up",
                            style: TextStyle(color: textColor),
                          ),
                        ),
                      ],

                      // Link κάτω από signup
                      if (view == AuthView.signup)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              view = AuthView.login;
                              errorMessage = null;
                            });
                          },
                          child: const Text(
                            "Already have an account?  Login",
                            style: TextStyle(color: textColor),
                          ),
                        ),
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

