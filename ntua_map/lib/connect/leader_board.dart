import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;

    return Scaffold(
      // ανοιχτό γαλάζιο φόντο (προσαρμόσ’ το αν έχεις άλλο background color)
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

                  const CenteredTitleBar(
                    title: 'Leaderboard',
                    showBack: true,
                    // αν θέλεις icon βάλε π.χ. icon: Icons.leaderboard,
                  ),

                  SizedBox(height: verticalGap),

                  // Κάρτα leaderboard στο κέντρο
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: media.size.width * 0.7,
                        child: const _LeaderboardCard(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // XP bubble, όπως στα υπόλοιπα pages
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),
      // ΔΕΝ βάζουμε bottomNavigationBar εδώ
    );
  }
}

class _LeaderboardCard extends StatelessWidget {
  const _LeaderboardCard();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;

    return Container(
      decoration: BoxDecoration(
        color: color12, // ροζ της κάρτας
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: media.size.width * 0.05,
        vertical: media.size.height * 0.02,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _Podium(),
          SizedBox(height: verticalGap),

          // Λίστα θέσεων – skeleton (χωρίς πραγματικά data)
          const _ScoreListSkeleton(),
        ],
      ),
    );
  }
}

/// Τα τρία “podiums” (2–1–3) στην κορυφή
class _Podium extends StatelessWidget {
  const _Podium();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double barWidth = media.size.width * 0.10;
    final double barBaseHeight = media.size.height * 0.05;

    Widget buildBar({
      required String label,
      required double heightFactor,
      required Color color,
    }) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            width: barWidth,
            height: barBaseHeight * heightFactor,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(label, style: mediumTextStyle(color: Colors.white)),
            ),
          ),
        ],
      );
    }

    return SizedBox(
      height: barBaseHeight * 2.4,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd
          buildBar(
            label: '2',
            heightFactor: 1.6,
            color: color7, // π.χ. μπλε-γκρι
          ),
          // 1st
          buildBar(
            label: '1',
            heightFactor: 2.0,
            color: color1, // ροζ/κόκκινο highlight
          ),
          // 3rd
          buildBar(
            label: '3',
            heightFactor: 1.4,
            color: color6, // πρασινο-γκρι
          ),
        ],
      ),
    );
  }
}

/// Skeleton για τη λίστα των θέσεων (χωρίς ονόματα/πόντους)
class _ScoreListSkeleton extends StatelessWidget {
  const _ScoreListSkeleton();

  @override
  Widget build(BuildContext context) {
    // π.χ. 7 θέσεις, με την 3η “highlighted”
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(7, (index) {
        final rank = index + 1;
        final bool highlighted = rank == 3;
        return _ScoreRowSkeleton(rank: rank, highlighted: highlighted);
      }),
    );
  }
}

class _ScoreRowSkeleton extends StatelessWidget {
  final int rank;
  final bool highlighted;

  const _ScoreRowSkeleton({required this.rank, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double rowHeight = media.size.height * 0.045;

    return Column(
      children: [
        SizedBox(
          height: rowHeight,
          child: Row(
            children: [
              // Αριστερά: θέση (1, 2, 3, ...)
              Text(rank.toString(), style: smallTextStyle(color: color8)),

              const SizedBox(width: 8),

              // Μεσαίο “name” box – άδειο skeleton
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: highlighted
                      ? Container(
                          height: rowHeight * 0.7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color11, width: 1.2),
                          ),
                          // δεν βάζουμε κείμενο εδώ – θα μπει αργότερα
                        )
                      : const SizedBox.shrink(),
                ),
              ),

              const SizedBox(width: 8),

              // Δεξιά: score box – άδειο skeleton
              SizedBox(
                width: media.size.width * 0.12,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    height: rowHeight * 0.5,
                    // Μικρό “placeholder” για τους πόντους – κενό
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(color: color8, thickness: 1),
      ],
    );
  }
}
