import 'package:flutter/material.dart';
import '../globals/colors.dart';

class CenteredTitleBar extends StatelessWidget {
  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final IconData? icon; // optional εικονίδιο δίπλα στον τίτλο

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
    final double barHeight = media.size.height * 0.12; // 12% ύψος
    final double horizontalPad = media.size.width * 0.06; // 6% πλάτος
    final double base = media.size.shortestSide;
    final double fontSize = base * 0.06; // ~6% short side
    final double iconSize = base * 0.07; // λίγο μεγαλύτερο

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

            // ΚΕΝΤΡΑΡΙΣΜΕΝΟ: icon + title σαν ένα block
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: color8, size: iconSize),
                    SizedBox(width: base * 0.02),
                  ],
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: color8,
                      fontWeight: FontWeight.bold,
                      fontSize: fontSize,
                    ),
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
