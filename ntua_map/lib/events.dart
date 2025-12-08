import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

class EventsPage extends StatelessWidget {
  const EventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;

    return Scaffold(
      backgroundColor: color3,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: verticalGap * 3),

                  const CenteredTitleBar(title: 'Events', showBack: true),

                  SizedBox(height: verticalGap * 1.2),

                  // ΜΙΚΡΟ calendar image στο κέντρο
                  Center(
                    child: Image.asset(
                      '../assets/connect/calendar.png',
                      width: media.size.width * 0.10, // πολύ μικρότερο
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: verticalGap * 1.2),

                  // Κάρτα με events (scrollable)
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: media.size.width * 0.7,
                        child: SingleChildScrollView(
                          child: const _EventsCardSkeleton(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // XP bubble
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),
      // no bottomNavigationBar εδώ
    );
  }
}

class _EventsCardSkeleton extends StatelessWidget {
  const _EventsCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalPad = media.size.height * 0.015;

    return Container(
      decoration: BoxDecoration(
        color: color12, // ροζ κάρτα
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: media.size.width * 0.05,
        vertical: verticalPad,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          // όσες άδειες γραμμές θέλεις, θα γίνουν scroll
          _EventRowSkeleton(),
          _EventRowSkeleton(),
          _EventRowSkeleton(),
          _EventRowSkeleton(),
          _EventRowSkeleton(),
          _EventRowSkeleton(),
          _EventRowSkeleton(),
          _EventRowSkeleton(),
        ],
      ),
    );
  }
}

class _EventRowSkeleton extends StatelessWidget {
  const _EventRowSkeleton();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double rowHeight = media.size.height * 0.045;

    return Column(
      children: [
        SizedBox(
          height: rowHeight,
          child: Align(
            alignment: Alignment.centerLeft,
            // κενό skeleton – αργότερα βάζεις κείμενο
            child: Text('', style: smallTextStyle(color: color11)),
          ),
        ),
        const Divider(color: color8, thickness: 1),
      ],
    );
  }
}
