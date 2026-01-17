import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/fonts.dart'; // Importing fonts.dart

const String aiChatbotTitle = 'AI Chatbot';

class CenteredTitleBar extends StatelessWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final IconData? icon; // optional icon next to the title

  const CenteredTitleBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double barHeight = media.size.height * 0.12; // 12% height
    final double horizontalPad = media.size.width * 0.06; // 6% width
    final double base = media.size.shortestSide;
    final double iconSize = base * 0.07; // slightly larger icon
    final double verticalGap = media.size.height * 0.2; // ~2% ύψος
    final double smallGap = media.size.height * 0.015; // ~1.5% ύψος

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPad),
      child: SizedBox(
        height: barHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (showBack)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: color8),
                  onPressed: onBack ?? () => Navigator.of(context).pop(),
                ),
              ),

            // Centered: icon + title as a block
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: color8, size: iconSize),
                    SizedBox(width: base * 0.02),
                  ],
                  SizedBox(height: verticalGap * 3),

                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: extraLargeTextStyle(
                      color: color8,
                    ), // Using the extraLargeTextStyle from fonts.dart
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
