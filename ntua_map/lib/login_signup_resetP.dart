import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/auth_service.dart';
import 'services/profile_service.dart'; // ✅ κρατάμε: για να γράφουμε name στο profile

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
      if (view == AuthView.login) {
        await AuthService().signIn(email: email, password: password);

        // ✅ Μετά από επιτυχημένο login πήγαινε στον χάρτη
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/map');
      } else if (view == AuthView.signup) {
        if (username.isEmpty) {
          setState(() => errorMessage = "Παρακαλώ συμπληρώστε Username.");
          return;
        }

        // ✅ secondary FirebaseAuth μέσω AuthService
        final authService = AuthService();
        await authService.signUp(email: email, password: password);

        final user = authService.currentUser;

        // ✅ κρατάμε το displayName στο Auth user όπως πριν
        await user?.updateDisplayName(username);

        // ✅ NEW: γράφουμε και στο Firestore profile το field "name"
        // ώστε το ProfilePage να το φορτώνει από data['name']
        await ProfileService().updateMyProfile({
          'name': username,
        });

        // ✅ Μετά από επιτυχημένο signup πήγαινε στον χάρτη
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/map');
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
                // Top row (back + title) όπως στο mock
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
                        const SizedBox(width: 48), // κρατάει ευθυγράμμιση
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
                            labelText: "Email",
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
                            labelText: "Email (Academic email)",
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: "Password",
                            border: OutlineInputBorder(),
                            isDense: true,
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
                                    fontSize: view == AuthView.reset ? 12.5 : 14,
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

