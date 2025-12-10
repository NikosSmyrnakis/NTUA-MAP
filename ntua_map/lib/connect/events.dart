import 'package:flutter/material.dart';
import '../../globals/colors.dart';
import '../../globals/XP.dart';
import '../../globals/titles.dart'; // CenteredTitleBar
import '../../globals/fonts.dart'; // text styles

// σωστό path όπως στο pubspec.yaml (χωρίς ../)
const String calendarAsset = 'assets/connect/calendar.png';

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
          // ΚΥΡΙΟ ΠΕΡΙΕΧΟΜΕΝΟ
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: verticalGap * 3),

                  const CenteredTitleBar(title: 'Events', showBack: true),

                  SizedBox(height: verticalGap * 1.2),

                  // Μικρό calendar image στο κέντρο
                  Center(
                    child: Image.asset(
                      calendarAsset,
                      width: media.size.width * 0.10,
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: verticalGap * 1.2),

                  // Κάρτα με events (scrollable)
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: media.size.width * 0.7,
                        child: const SingleChildScrollView(
                          child: EventsCardSkeleton(),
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
      // εδώ όντως δεν έχει bottomNavigationBar
    );
  }
}

class EventsCardSkeleton extends StatelessWidget {
  const EventsCardSkeleton({super.key});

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
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
        ],
      ),
    );
  }
}

class EventRowSkeleton extends StatelessWidget {
  const EventRowSkeleton({super.key});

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
            child: Text('', style: smallTextStyle(color: color11)),
          ),
        ),
        const Divider(color: color8, thickness: 1),
      ],
    );
  }
}
