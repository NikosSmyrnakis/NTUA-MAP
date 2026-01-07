import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

// Φέρνουμε το PlaceBottomSheet & PlaceType, όπως στο MapPage
import '../map_page/place_detail_sheets.dart';
import 'leader_board.dart';
import 'events.dart';

class ConnectPage extends StatelessWidget {
  const ConnectPage({super.key});

  void _openPlaceSheet(
    BuildContext context, {
    required PlaceType type,
    required String title,
    List<String>? levelNames,
    List<String>? floorImages,
    double? coef,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PlaceBottomSheet(
        type: type,
        title: title,
        levelNames: levelNames,
        floorImages: floorImages,
        coef: coef,
      ),
    );
  }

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
                    title: 'Connect',
                    showBack: false,
                    icon: Icons.people,
                  ),

                  SizedBox(height: verticalGap),

                  _ConnectButton(
                    icon: Icons.person,
                    label: 'Board',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LeaderboardPage(),
                        ),
                      );
                    },
                  ),

                  _ConnectButton(
                    icon: Icons.book,
                    label: 'Events',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const EventsPage(),
                        ),
                      );
                    },
                  ),

                  // -------- RESTAURANT BUTTON --------
                  _ConnectButton(
                    icon: Icons.restaurant,
                    label: 'Restaurant',
                    onTap: () {
                      _openPlaceSheet(
                        context,
                        type: PlaceType.restaurant,
                        title: 'Central Restaurant',
                        coef: 0.75,
                      );
                    },
                  ),

                  // -------- LIBRARIES BUTTON --------
                  _ConnectButton(
                    icon: Icons.library_books,
                    label: 'Libraries',
                    onTap: () {
                      _openPlaceSheet(
                        context,
                        type: PlaceType.centralLibrary,
                        title: 'Central Library',
                        coef: 0.65,
                      );
                    },
                  ),

                  _ConnectButton(
                    icon: Icons.nfc,
                    label: 'Scan NFC',
                    onTap: () =>
                        _showMessage(context, 'You clicked on Scan NFC'),
                  ),
                ],
              ),
            ),
          ),

          // ------- XP BUBBLE ΣΤΙΣ ΙΔΙΕΣ ΣΥΝΤΕΤΑΓΜΕΝΕΣ ΜΕ MapPage -------
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),

      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
    );
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: smallTextStyle(color: color11)),
      ),
    );
  }
}

class _ConnectButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ConnectButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double gap = media.size.height * 0.01; // ~1% ύψος
    final double buttonHeight = media.size.height * 0.07; // ύψος button ~7%
    final double radius = buttonHeight * 0.4; // radius ανάλογος του ύψους
    final double horizontalPad = media.size.width * 0.06;
    final double iconTextSpace = media.size.width * 0.03;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: buttonHeight,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: color5,
                borderRadius: BorderRadius.circular(radius), // pill shape
              ),
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Icon(icon, color: color8),
                  SizedBox(width: iconTextSpace),
                  Text(label, style: mediumTextStyle(color: color8)),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: gap),
      ],
    );
  }
}
