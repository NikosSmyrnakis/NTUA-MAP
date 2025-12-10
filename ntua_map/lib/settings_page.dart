import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // <-- text styles

import 'settings/about.dart';
import 'settings/notifications.dart';
import 'profile.dart';

import 'services/auth_service.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02; // ~2% ύψος

    return Scaffold(
      backgroundColor: color12, // light pink background

      body: Stack(
        children: [
          // ------- ΚΥΡΙΟ ΠΕΡΙΕΧΟΜΕΝΟ (ΤΙΤΛΟΣ + BUTTONS) -------
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04), // 4% πλάτος
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // αφήνουμε χώρο κάτω από το XP που είναι σε Positioned
                  SizedBox(height: verticalGap * 3),

                  // Κεντραρισμένος τίτλος σελίδας
                  const CenteredTitleBar(
                    title: 'Settings',
                    showBack: false,
                    icon: Icons.settings,
                  ),

                  SizedBox(height: verticalGap),

                  _SettingsButton(
                    icon: Icons.person,
                    label: 'Profile',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfilePage(),
                        ),
                      );
                    },
                  ),

                  _SettingsButton(
                    icon: Icons.notifications,
                    label: 'Notifications',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const NotificationsPage(),
                        ),
                      );
                    },
                  ),

                  _SettingsButton(
                    icon: Icons.info_outline,
                    label: 'About',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AboutPage(),
                        ),
                      );
                    },
                  ),

                  _SettingsButton(
		    icon: Icons.logout,
		    label: 'Log out',
		    onTap: () async {
		      await AuthService().signOut(); // sign out από authApp

		      if (!context.mounted) return;

		      Navigator.pushNamedAndRemoveUntil(
		        context,
		        '/login',
		        (route) => false, // καθαρίζει όλο το back stack
		      );
		    },
		  ),
                ],
              ),
            ),
          ),

          // ------- XP BUBBLE ΣΤΙΣ ΙΔΙΕΣ ΣΥΝΤΕΤΑΓΜΕΝΕΣ ΜΕ ConnectPage / MapPage -------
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

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: smallTextStyle(color: color11), // άσπρα γράμματα στο snackbar
        ),
      ),
    );
  }
}

class _SettingsButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SettingsButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Icon(icon, color: color8),
          title: Text(label, style: mediumTextStyle()),
          onTap: onTap,
        ),
        const Divider(color: color8),
      ],
    );
  }
}
