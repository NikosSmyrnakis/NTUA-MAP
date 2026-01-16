import 'package:flutter/material.dart';
import '../globals/colors.dart';
// import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02; // ~2% ύψος
    final double smallGap = media.size.height * 0.015; // ~1.5% ύψος

    return Scaffold(
      backgroundColor: color13, // background = Pink

      body: Stack(
        children: [
          // ------- ΚΥΡΙΟ ΠΕΡΙΕΧΟΜΕΝΟ -------
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04), // 4% πλάτος
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // χώρος κάτω από το XP που είναι σε Positioned
                  SizedBox(height: verticalGap * 3),

                  // Τίτλος σελίδας με back και ΧΩΡΙΣ icon
                  const CenteredTitleBar(title: 'About', showBack: true),

                  SizedBox(height: verticalGap),

                  // Subtitle
                  Text(
                    'About the app',
                    style: largeTextStyle(),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: smallGap),

                  // Main description
                  Text(
                    'NTUAmap is your ultimate guide to the NTUA Campus.\n'
                    'Find precise indoor and outdoor routes \n to classrooms, labs, and buildings.\n'
                    'Locate nearby restrooms, parking areas,\n and cafeterias in seconds.\n'
                    'Check daily menus, share photos, \nand earn points for your contributions.\n'
                    'Need help? Ask your personal ChatBot or browse useful \ntools and links — all gathered in one \n'
                    'smart, interactive app that makes student \nlife simpler, smarter, and more connected.',
                    style: mediumTextStyle(),
                    textAlign: TextAlign.center,
                  ),

                  const Spacer(),
                  //names
                  Text(
                    'Developed by:\n'
                    'Marina Fragkouli\n'
                    'Michalis Frantzeskakis\n'
                    'Nikolas Smyrnakis\n',
                    style: mediumTextStyle(),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),

                  // Footer
                  Text(
                    '© 2025 NTUAmap. All rights reserved.',
                    style: smallTextStyle(),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: smallGap / 2),
                  Text(
                    'Contact: ntuamap.team@gmail.com',
                    style: smallTextStyle(),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // ------- XP BUBBLE (ίδιες συντεταγμένες με Settings/Connect) -------
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),

      // bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }
}
