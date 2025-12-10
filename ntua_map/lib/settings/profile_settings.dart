import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/fonts.dart';
import '../globals/NavBar.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../login_signup_resetP.dart';

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final _auth = AuthService();
  final _profileService = ProfileService();

  bool _loading = false;

  // controllers για password change
  final TextEditingController _currentPassCtrl = TextEditingController();
  final TextEditingController _newPassCtrl = TextEditingController();
  final TextEditingController _confirmPassCtrl = TextEditingController();

  // controller για delete confirmation
  final TextEditingController _deletePassCtrl = TextEditingController();

  @override
  void dispose() {
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    _deletePassCtrl.dispose();
    super.dispose();
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: smallTextStyle(color: color11)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // =========================
  // ✅ CHANGE PASSWORD SHEET
  // =========================
  void _openChangePasswordSheet() {
    _currentPassCtrl.clear();
    _newPassCtrl.clear();
    _confirmPassCtrl.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: color12,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        final media = MediaQuery.of(context);
        return Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 18,
            bottom: media.viewInsets.bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Change password", style: mediumTextStyle()),
              const SizedBox(height: 12),

              _Field(
                controller: _currentPassCtrl,
                hint: "Current password",
                obscure: true,
              ),
              const SizedBox(height: 8),
              _Field(
                controller: _newPassCtrl,
                hint: "New password",
                obscure: true,
              ),
              const SizedBox(height: 8),
              _Field(
                controller: _confirmPassCtrl,
                hint: "Confirm new password",
                obscure: true,
              ),
              const SizedBox(height: 14),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _loading ? null : _handleChangePassword,
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Save",
                          style: TextStyle(color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleChangePassword() async {
    final current = _currentPassCtrl.text.trim();
    final newP = _newPassCtrl.text.trim();
    final confirm = _confirmPassCtrl.text.trim();

    if (current.isEmpty || newP.isEmpty || confirm.isEmpty) {
      _snack("Συμπλήρωσε όλα τα πεδία.");
      return;
    }
    if (newP != confirm) {
      _snack("Οι κωδικοί δεν ταιριάζουν.");
      return;
    }
    if (newP.length < 6) {
      _snack("Ο κωδικός πρέπει να έχει ≥ 6 χαρακτήρες.");
      return;
    }

    setState(() => _loading = true);
    try {
      await _auth.changePassword(
        currentPassword: current,
        newPassword: newP,
      );

      if (!mounted) return;
      Navigator.pop(context); // κλείσε sheet
      _snack("Ο κωδικός άλλαξε!");
    } catch (e) {
      _snack("Σφάλμα αλλαγής κωδικού: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // =========================
  // ✅ DELETE ACCOUNT DIALOG
  // =========================
  Future<void> _openDeleteDialog() async {
    _deletePassCtrl.clear();

    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: SizedBox(
            height: 220,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Delete Account", style: mediumTextStyle()),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Text(
                    "Are you sure you want to delete your account? "
                    "This will permanently erase your account.",
                    textAlign: TextAlign.center,
                    style: smallTextStyle(),
                  ),
                ),
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: _Field(
                    controller: _deletePassCtrl,
                    hint: "Current password",
                    obscure: true,
                  ),
                ),

                const Spacer(),
                const Divider(height: 1),

                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.pop(context, false),
                        child: SizedBox(
                          height: 52,
                          child: Center(
                            child: Text("Cancel", style: mediumTextStyle()),
                          ),
                        ),
                      ),
                    ),
                    Container(width: 1, height: 52, color: Colors.black12),
                    Expanded(
                      child: InkWell(
                        onTap: () => Navigator.pop(context, true),
                        child: SizedBox(
                          height: 52,
                          child: Center(
                            child: Text(
                              "Delete",
                              style: mediumTextStyle(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (ok == true) {
      await _handleDeleteAccount();
    }
  }

  Future<void> _handleDeleteAccount() async {
    final pass = _deletePassCtrl.text.trim();
    if (pass.isEmpty) {
      _snack("Βάλε τον τρέχοντα κωδικό για επιβεβαίωση.");
      return;
    }

    setState(() => _loading = true);
    try {
      // 1) delete firestore doc
      await _profileService.deleteMyProfileDoc();

      // 2) delete auth account
      await _auth.deleteAccount(currentPassword: pass);

      if (!mounted) return;

      // 3) ΠΗΓΑΙΝΕ ΣΤΟ SIGN UP
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(initialView: AuthView.signup),
        ),
        (route) => false,
      );
    } catch (e) {
      _snack("Σφάλμα διαγραφής: $e");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = _auth.currentUser?.email ?? "example@mail.com";

    return Scaffold(
      backgroundColor: color12,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),

              // Header όπως Figma (left aligned)
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    "Profile Settings",
                    style: mediumTextStyle().copyWith(fontSize: 20),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // -------- EMAIL (readonly) --------
              _SettingRow(
                label: "Log in mail",
                value: email,
                showEdit: false, // ✅ email not changeable
                onTap: null,
              ),

              const SizedBox(height: 22),

              // -------- PASSWORD (editable) --------
              _SettingRow(
                label: "Password",
                value: "********",
                showEdit: true,
                onTap: _openChangePasswordSheet,
              ),

              const SizedBox(height: 30),

              // -------- DELETE ACCOUNT --------
              InkWell(
                onTap: _loading ? null : _openDeleteDialog,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    "Delete my account",
                    style: smallTextStyle(color: Colors.red.shade700),
                  ),
                ),
              ),
              const Divider(color: Colors.black54, height: 1),

              const Spacer(),
            ],
          ),
        ),
      ),

      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
    );
  }
}

// ------------------------------------------------------------

class _SettingRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showEdit;
  final VoidCallback? onTap;

  const _SettingRow({
    required this.label,
    required this.value,
    required this.showEdit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: smallTextStyle().copyWith(color: Colors.black54)),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: smallTextStyle(),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showEdit)
                const Icon(Icons.edit, size: 18, color: Colors.black),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(color: Colors.black54, height: 1),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool obscure;

  const _Field({
    required this.controller,
    required this.hint,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      style: smallTextStyle(),
    );
  }
}

