import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

import '../services/auth_service.dart';
import '../services/notification_service.dart';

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
    double? coef, // ✅ added (from the first)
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
        coef: coef, // ✅ added (from the first)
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
                        coef: 0.75, // ✅ kept from the first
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
                        coef: 0.65, // ✅ kept from the first
                      );
                    },
                  ),

                  _ConnectButton(
                    icon: Icons.nfc,
                    label: 'Scan NFC',
                    onTap: () async {
                      await _simulateNfcScan(context); // ✅ added feature
                    },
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

void showTopToast(BuildContext context, String msg) {
  showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'toast',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 150),
    pageBuilder: (_, __, ___) {
      return SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  msg,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, anim, __, child) {
      return FadeTransition(opacity: anim, child: child);
    },
  );

  Future.delayed(const Duration(seconds: 2), () {
    final nav = Navigator.of(context, rootNavigator: true);
    if (nav.canPop()) nav.pop();
  });
}

Future<void> _simulateNfcScan(BuildContext context) async {
  // 0) Must have user
  final user = AuthService().currentUser;
  if (user == null) {
    ConnectPage._showMessage(context, 'No user logged in');
    return;
  }

  // 1) Always increment XP (core action)
  try {
    final db = FirebaseFirestore.instanceFor(app: Firebase.app());
    await db.collection('users').doc(user.uid).set({
      'xp': FieldValue.increment(5),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  } catch (e) {
    ConnectPage._showMessage(context, 'XP write Error: $e');
    return;
  }
  try {
    final notif = NotificationService();
    await notif.addXpNotification(delta: 5, reason: 'NFC scan');
  } catch (_) {}

  // 2) Show in-app message ONLY if inappnotifications == true
  try {
    final doc = await FirebaseFirestore.instanceFor(
      app: Firebase.app(),
    ).collection('users').doc(user.uid).get();

    final inApp = (doc.data()?['inappnotifications'] as bool?) ?? false;

    if (inApp) {
      showTopToast(context, 'XP +5 ✅');
    }
  } catch (e) {
    // If toggle read fails, be silent (or show error if you prefer)
  }
}
