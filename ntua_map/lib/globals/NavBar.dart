
import 'package:flutter/material.dart';
import '../globals/colors.dart';

class CustomBottomNavBar extends StatelessWidget {
  const CustomBottomNavBar();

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
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBarItem(icon: Icons.location_on, label: 'Map', isSelected: true),
          _NavBarItem(icon: Icons.people, label: 'Connect'),
          _NavBarItem(icon: Icons.chat_bubble_outline, label: 'ChatBot'),
          _NavBarItem(icon: Icons.settings, label: 'Settings'),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;

  const _NavBarItem({
    required this.icon,
    required this.label,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isSelected ? color2 : color2.withValues(alpha: 0.5);
    return Column(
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
    );
  }
}