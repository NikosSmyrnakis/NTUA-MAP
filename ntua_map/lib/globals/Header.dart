
import 'package:flutter/material.dart';
import '../globals/colors.dart';
class HeaderRow extends StatelessWidget {
  final String title;
  final int xp;

  final Color? titleColor;

  const HeaderRow({required this.title, required this.xp, this.titleColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: titleColor ?? color11,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color1.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: color1),
            ),
            child: Row(
              children: [
                Text(
                  'XP:$xp',
                  style: const TextStyle(
                    color: color8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.person,
                  color: color11,
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}