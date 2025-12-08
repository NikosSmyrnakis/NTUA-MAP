import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

import 'profile_settings.dart';
import 'roadmap.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Name Surname',
  );
  final FocusNode _nameFocusNode = FocusNode();

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: smallTextStyle(color: color11)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02; // ~2% ύψος
    final double fieldGap = media.size.height * 0.015;

    return Scaffold(
      backgroundColor: color12, // light pink background

      body: Stack(
        children: [
          // ------- ΚΥΡΙΟ ΠΕΡΙΕΧΟΜΕΝΟ -------
          SafeArea(
            child: GestureDetector(
              // tap οπουδήποτε έξω -> κλείνει το keyboard
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(media.size.width * 0.04), // 4% πλάτος
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // χώρος κάτω από XP
                      SizedBox(height: verticalGap * 3),

                      // Τίτλος σελίδας με back + icon user
                      const CenteredTitleBar(
                        title: 'Profile',
                        showBack: true,
                        icon: Icons.person,
                      ),

                      SizedBox(height: verticalGap),

                      // ---------- FIELDS ----------
                      _ProfileField(
                        label: 'Name',
                        valueWidget: TextField(
                          controller: _nameController,
                          focusNode: _nameFocusNode,
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                          ),
                          style: smallTextStyle(),
                        ),
                        onEditTap: () {
                          _nameFocusNode.requestFocus();
                        },
                      ),

                      SizedBox(height: fieldGap),

                      _ProfileField(
                        label: 'Date of birth',
                        valueWidget: Text(
                          '06 Oct 2003',
                          style: smallTextStyle(),
                        ),
                        onEditTap: () {
                          _showMessage(
                            context,
                            'Change date of birth (not implemented yet)',
                          );
                        },
                      ),

                      SizedBox(height: fieldGap),

                      _ProfileField(
                        label: 'Gender',
                        valueWidget: Text('Female', style: smallTextStyle()),
                        onEditTap: () {
                          _showMessage(
                            context,
                            'Change gender (not implemented yet)',
                          );
                        },
                      ),

                      SizedBox(height: fieldGap),

                      _ProfileField(
                        label: 'XP',
                        valueWidget: Text('125', style: smallTextStyle()),
                      ),

                      SizedBox(height: fieldGap),

                      _ProfileField(
                        label: 'Current semester',
                        valueWidget: Text('7', style: smallTextStyle()),
                      ),

                      SizedBox(height: verticalGap * 1.5),

                      // ---------- BUTTONS ----------
                      _ProfileButton(
                        label: 'Profile Settings',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ProfileSettingsPage(),
                            ),
                          );
                        },
                      ),

                      _ProfileButton(
                        label: 'Roadmap',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RoadmapPage(),
                            ),
                          );
                        },
                      ),

                      // extra κενό για να μη "κολλάει" στο bottom nav
                      SizedBox(height: media.size.height * 0.08),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ------- XP BUBBLE ΣΤΙΣ ΙΔΙΕΣ ΣΥΝΤΕΤΑΓΜΕΝΕΣ ΜΕ Map/Connect/Settings -------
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

// Μικρό widget για κάθε field (label + value + pencil + divider)
class _ProfileField extends StatelessWidget {
  final String label;
  final Widget valueWidget;
  final VoidCallback? onEditTap;

  const _ProfileField({
    required this.label,
    required this.valueWidget,
    this.onEditTap,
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
            Expanded(child: valueWidget),
            if (onEditTap != null)
              IconButton(
                icon: const Icon(Icons.edit, size: 18, color: color8),
                onPressed: onEditTap,
              ),
          ],
        ),
        const Divider(color: color8),
      ],
    );
  }
}

// Buttons ίδιο στιλ με ConnectPage (color5, pill shape)
class _ProfileButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ProfileButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double gap = media.size.height * 0.01;
    final double buttonHeight = media.size.height * 0.07;
    final double radius = buttonHeight * 0.4;
    final double horizontalPad = media.size.width * 0.06;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: buttonHeight,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: color5,
                borderRadius: BorderRadius.circular(radius),
              ),
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              child: Center(
                child: Text(label, style: mediumTextStyle(color: color8)),
              ),
            ),
          ),
        ),
        SizedBox(height: gap),
      ],
    );
  }
}
