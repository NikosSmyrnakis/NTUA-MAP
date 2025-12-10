import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

// TODO: replace these with your actual asset paths
const String _pillActiveAsset = '../assets/roadmap/pill_active.png';
const String _pillInactiveAsset = '../assets/roadmap/pill_inactive.png';
const String _chestActiveAsset = '../assets/roadmap/chest_active.png';
const String _chestInactiveAsset = '../assets/roadmap/chest_inactive.png';
const String _certificateActiveAsset =
    '../assets/roadmap/certificate_active.png';
const String _certificateInactiveAsset =
    '../assets/roadmap/certificate_inactive.png';
const String _hatAsset = '../assets/roadmap/hat.png';

class RoadmapPage extends StatelessWidget {
  const RoadmapPage({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;

    return Scaffold(
      backgroundColor: color3,
      body: Stack(
        children: [
          // -------- ΚΥΡΙΟ ΠΕΡΙΕΧΟΜΕΝΟ --------
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: verticalGap * 3),

                  const CenteredTitleBar(title: 'Roadmap', showBack: true),

                  SizedBox(height: verticalGap),

                  // Το “μονοπάτι” της διαδρομής
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: media.size.width * 0.35,
                        child: const _RoadmapTrack(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // -------- XP BUBBLE --------
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }
}

enum RoadmapStepState { done, current, locked }

// helper: active vs inactive για ΟΛΑ τα instances
extension RoadmapStateX on RoadmapStepState {
  bool get isActive =>
      this == RoadmapStepState.done || this == RoadmapStepState.current;

  bool get isInactive => this == RoadmapStepState.locked;
}

/// Κύρια κάθετη διαδρομή: 1–10
class _RoadmapTrack extends StatelessWidget {
  const _RoadmapTrack();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double itemSpacing = media.size.height * 0.03;

    Widget alignStep(Widget child, bool left) {
      return Align(
        alignment: left ? Alignment.centerLeft : Alignment.centerRight,
        child: child,
      );
    }

    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1
          alignStep(
            const _RoadmapPill(step: 1, state: RoadmapStepState.done),
            false,
          ),
          SizedBox(height: itemSpacing),

          // 2
          alignStep(
            const _RoadmapPill(step: 2, state: RoadmapStepState.done),
            true,
          ),
          SizedBox(height: itemSpacing * 0.7),

          // Chest (unlocked/active)
          alignStep(const _RoadmapChest(state: RoadmapStepState.done), false),
          SizedBox(height: itemSpacing),

          // 3
          alignStep(
            const _RoadmapPill(step: 3, state: RoadmapStepState.done),
            false,
          ),
          SizedBox(height: itemSpacing),

          // 4
          alignStep(
            const _RoadmapPill(step: 4, state: RoadmapStepState.done),
            true,
          ),
          SizedBox(height: itemSpacing * 0.7),

          // Chest (unlocked)
          alignStep(const _RoadmapChest(state: RoadmapStepState.done), false),
          SizedBox(height: itemSpacing),

          // 5
          alignStep(
            const _RoadmapPill(step: 5, state: RoadmapStepState.done),
            true,
          ),
          SizedBox(height: itemSpacing * 0.7),

          // Chest (unlocked)
          alignStep(const _RoadmapChest(state: RoadmapStepState.done), false),
          SizedBox(height: itemSpacing),

          // 6
          alignStep(
            const _RoadmapPill(step: 6, state: RoadmapStepState.done),
            false,
          ),
          SizedBox(height: itemSpacing),

          // 7 – current
          alignStep(
            const _RoadmapPill(
              step: 7,
              state: RoadmapStepState.current,
              showHat: true,
            ),
            true,
          ),
          SizedBox(height: itemSpacing),

          // 8 – locked
          alignStep(
            const _RoadmapPill(step: 8, state: RoadmapStepState.locked),
            false,
          ),
          SizedBox(height: itemSpacing * 0.7),

          // Chest – locked (inactive)
          alignStep(const _RoadmapChest(state: RoadmapStepState.locked), true),
          SizedBox(height: itemSpacing),

          // 9 – locked
          alignStep(
            const _RoadmapPill(step: 9, state: RoadmapStepState.locked),
            false,
          ),
          SizedBox(height: itemSpacing),

          // 10 – locked
          alignStep(
            const _RoadmapPill(step: 10, state: RoadmapStepState.locked),
            true,
          ),
          SizedBox(height: itemSpacing),

          // Certificate – locked (inactive)
          alignStep(
            const _RoadmapCertificate(state: RoadmapStepState.locked),
            false,
          ),
          SizedBox(height: itemSpacing),
        ],
      ),
    );
  }
}

/// Pill με αριθμό (1–10) - active / inactive + ειδικό current
class _RoadmapPill extends StatelessWidget {
  final int step;
  final RoadmapStepState state;
  final bool showHat;

  const _RoadmapPill({
    required this.step,
    required this.state,
    this.showHat = false,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double size = media.size.width * 0.16;

    final bool isCurrent = state == RoadmapStepState.current;
    final String asset = state.isActive ? _pillActiveAsset : _pillInactiveAsset;

    return SizedBox(
      height: size * 1.6,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ροζ δαχτυλίδι μόνο στο current (αλλά το pill είναι πάλι active)
          if (isCurrent)
            Container(
              width: size * 1.3,
              height: size * 1.3,
              decoration: BoxDecoration(
                color: Colors.pinkAccent.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            ),

          // pill image (active/inactive)
          Image.asset(asset, width: size, fit: BoxFit.contain),

          // αριθμός
          Transform.translate(
            offset: const Offset(0, -20),
            child: Text(
              step.toString(),
              style: bubblyNumberTextStyle(
                fontSize: size * 0.6,
                color: color11,
              ),
            ),
          ),

          // καπελάκι μόνο στο current που έχουμε ορίσει
          if (showHat)
            Align(
              alignment: Alignment.center,
              child: Transform.translate(
                offset: Offset(0, -size * 0.6),
                child: Image.asset(
                  _hatAsset,
                  width: size * 0.9,
                  fit: BoxFit.contain,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Σεντούκι (reward) – active ή inactive
class _RoadmapChest extends StatelessWidget {
  final RoadmapStepState state;

  const _RoadmapChest({required this.state});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double size = media.size.width * 0.17;

    final String asset = state.isActive
        ? _chestActiveAsset
        : _chestInactiveAsset;

    return SizedBox(
      height: size * 1.2,
      child: Image.asset(asset, width: size, fit: BoxFit.contain),
    );
  }
}

/// Τελικό certificate – active ή inactive
class _RoadmapCertificate extends StatelessWidget {
  final RoadmapStepState state;

  const _RoadmapCertificate({required this.state});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double size = media.size.width * 0.20;

    final String asset = state.isActive
        ? _certificateActiveAsset
        : _certificateInactiveAsset;

    return SizedBox(
      height: size * 1.5,
      child: Image.asset(asset, width: size, fit: BoxFit.contain),
    );
  }
}
