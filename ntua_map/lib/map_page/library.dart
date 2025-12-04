// ---------------------- LIBRARY ----------------------
import 'package:flutter/material.dart';
import '../globals/colors.dart';
import 'place_detail_sheets.dart';

class LibrarySheet extends StatelessWidget {
  final String title;
  final String subtitle;

  const LibrarySheet({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusRow(isOpen: true),
        const SizedBox(height: 8),
        Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color11,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.star, size: 18, color: color10),
              Icon(Icons.star, size: 18, color: color10),
              Icon(Icons.star, size: 18, color: color10),
              Icon(Icons.star, size: 18, color: color10),
              Icon(Icons.star_border, size: 18, color: color10),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            subtitle,
            style: const TextStyle(
              color: color11,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const PhotoRow(),
        const SizedBox(height: 16),
        const Text(
          'Were there seats to sit?',
          style: TextStyle(
            color: color11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        const EmojiRow(),
      ],
    );
  }
}