import 'package:flutter/material.dart';
import '../globals/colors.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
  });

  void _handleTap(BuildContext context, int index) {
    if (index == currentIndex) return; // ήδη εδώ, μη κάνεις τίποτα

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/map');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/connect');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/chatbot');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: color1.withValues(alpha: 0.8),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      padding: EdgeInsets.only(
        top: 8.0,
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBarItem(
            icon: Icons.location_on,
            label: 'Map',
            isSelected: currentIndex == 0,
            onTap: () => _handleTap(context, 0),
          ),
          _NavBarItem(
            icon: Icons.people,
            label: 'Connect',
            isSelected: currentIndex == 1,
            onTap: () => _handleTap(context, 1),
          ),
          _NavBarItem(
            icon: Icons.chat_bubble_outline,
            label: 'ChatBot',
            isSelected: currentIndex == 2,
            onTap: () => _handleTap(context, 2),
          ),
          _NavBarItem(
            icon: Icons.settings,
            label: 'Settings',
            isSelected: currentIndex == 3,
            onTap: () => _handleTap(context, 3),
          ),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isSelected ? color2 : color2.withValues(alpha: 0.5);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
