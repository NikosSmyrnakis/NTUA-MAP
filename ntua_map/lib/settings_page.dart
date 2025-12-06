import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // <- CenteredTitleBar

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02; // ~2% ύψος

    return Scaffold(
      backgroundColor: color12, // light pink background

      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(media.size.width * 0.04), // 4% πλάτος
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Κεντραρισμένος τίτλος σελίδας
              const CenteredTitleBar(
                title: 'Settings',
                showBack: false,
                icon: Icons.settings,
              ),
              SizedBox(height: verticalGap),

              // XP bubble από το XP.dart
              const HeaderRow(),

              SizedBox(height: verticalGap),

              _SettingsButton(
                icon: Icons.person,
                label: 'Profile',
                onTap: () => _showMessage(context, 'You clicked on Profile'),
              ),

              _SettingsButton(
                icon: Icons.notifications,
                label: 'Notifications',
                onTap: () =>
                    _showMessage(context, 'You clicked on Notifications'),
              ),

              _SettingsButton(
                icon: Icons.info_outline,
                label: 'About',
                onTap: () => _showMessage(context, 'You clicked on About'),
              ),

              _SettingsButton(
                icon: Icons.logout,
                label: 'Log out',
                onTap: () => _showMessage(context, 'You clicked on Log out'),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3,),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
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
          title: Text(
            label,
            style: const TextStyle(color: color8, fontSize: 18),
          ),
          onTap: onTap,
        ),
        const Divider(color: color8),
      ],
    );
  }
}
