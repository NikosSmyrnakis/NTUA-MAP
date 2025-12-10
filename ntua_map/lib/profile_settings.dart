import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final TextEditingController _emailController = TextEditingController(
    text: 'example@mail.com',
  );
  final TextEditingController _passwordController = TextEditingController(
    text: '********',
  );

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _showDeleteDialog(BuildContext context) {
  final rootContext = context; // keep the Scaffold context

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogCtx) {
      return AlertDialog(
        title: Text('Delete Account', style: mediumTextStyle()),
        content: Text(
          'Are you sure you want to delete your account? '
          'This will permanently erase your account.',
          style: smallTextStyle(),
          textAlign: TextAlign.center,
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        contentPadding:
            const EdgeInsets.only(top: 16, left: 24, right: 24, bottom: 8),

        // put a Row *inside* actions, not Expanded directly
        actions: [
          SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    child: Text('Cancel', style: mediumTextStyle()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(dialogCtx).pop();

                      ScaffoldMessenger.of(rootContext).clearSnackBars();
                      ScaffoldMessenger.of(rootContext).showSnackBar(
                        SnackBar(
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: color8,
                          content: Text(
                            'You pressed Delete',
                            style: smallTextStyle(color: color11),
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'Delete',
                      style: mediumTextStyle().copyWith(color: color9),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}


  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;
    final double fieldGap = media.size.height * 0.02;

    return Scaffold(
      backgroundColor: color12, // light pink

      body: Stack(
        children: [
          // ------- MAIN CONTENT -------
          SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(media.size.width * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // space under XP bubble
                      SizedBox(height: verticalGap * 3),

                      const CenteredTitleBar(
                        title: 'Profile Settings',
                        showBack: true,
                      ),

                      SizedBox(height: verticalGap * 2),

                      // Log in mail
                      _SettingsEditableField(
                        label: 'Log in mail',
                        controller: _emailController,
                        focusNode: _emailFocusNode,
                        isPassword: false,
                      ),

                      SizedBox(height: fieldGap),

                      // Password
                      _SettingsEditableField(
                        label: 'Password',
                        controller: _passwordController,
                        focusNode: _passwordFocusNode,
                        isPassword: true,
                      ),

                      SizedBox(height: fieldGap * 1.5),

                      // Delete my account
                      GestureDetector(
                        onTap: () => _showDeleteDialog(context),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delete my account',
                              style: mediumTextStyle(color: color9),
                            ),
                            const SizedBox(height: 4),
                            const Divider(color: color2),
                          ],
                        ),
                      ),

                      SizedBox(height: media.size.height * 0.08),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ------- XP BUBBLE -------
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),

      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }
}

// Reusable editable field with label + pencil + underline
class _SettingsEditableField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isPassword;

  const _SettingsEditableField({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.isPassword,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double labelFontSize = media.size.height * 0.015;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: smallTextStyle().copyWith(fontSize: labelFontSize)),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                obscureText: isPassword,
                decoration: const InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                ),
                style: smallTextStyle(color: color2),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit, size: 18, color: color8),
              onPressed: () => focusNode.requestFocus(),
            ),
          ],
        ),
        const Divider(color: color2),
      ],
    );
  }
}
