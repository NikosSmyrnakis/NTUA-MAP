import 'package:flutter/material.dart';
import '../globals/colors.dart';

class HeaderRow extends StatelessWidget {
  /// Default XP value αν δεν δοθεί τίποτα
  final int xp;

  const HeaderRow({super.key, this.xp = 120});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end, // μόνο το bubble δεξιά
        children: [
          GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('You pressed XP once')),
              );
            },
            onLongPress: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('You continuously pressed XP')),
              );
            },
            child: Container(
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
                      color: color8, // μαύρα γράμματα
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.person, color: color11, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
