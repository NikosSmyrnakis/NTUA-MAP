import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../globals/colors.dart';
import '../globals/XP.dart';
import '../globals/titles.dart';
import '../globals/fonts.dart';
import '../services/auth_service.dart';
import '../services/reward_service.dart';
import 'chest_open_page.dart';

// ✅ NEW: RouteObserver χωρίς circular import
import '../globals/route_observer.dart';

// assets
const String _pillActiveAsset = 'assets/roadmap/pill_active.png';
const String _pillInactiveAsset = 'assets/roadmap/pill_inactive.png';
const String _chestActiveAsset = 'assets/roadmap/chest_active.png';
const String _chestInactiveAsset = 'assets/roadmap/chest_inactive.png';
const String _certificateActiveAsset = 'assets/roadmap/certificate_active.png';
const String _certificateInactiveAsset =
    'assets/roadmap/certificate_inactive.png';
const String _hatAsset = 'assets/roadmap/hat.png';

class RoadmapPage extends StatefulWidget {
  const RoadmapPage({super.key});

  @override
  State<RoadmapPage> createState() => _RoadmapPageState();
}

class _RoadmapPageState extends State<RoadmapPage> with RouteAware {
  FirebaseFirestore get _db =>
      FirebaseFirestore.instanceFor(app: Firebase.app());

  static const String _debugEmail = 'el22429@mail.ntua.gr';

  // ===== SAME LOGIC AS ProfilePage (fallback) =====
  int? _extractAdmissionYear(String email) {
    final local = email.split('@').first;
    final match = RegExp(r'(\d{2})').firstMatch(local);
    if (match == null) return null;

    final yy = int.tryParse(match.group(1)!);
    if (yy == null) return null;

    return 2000 + yy;
  }

  int _calculateSemester(int admissionYear, DateTime now) {
    DateTime periodStart = DateTime(admissionYear, 9, 28);
    int sem = 1;

    if (now.isBefore(periodStart)) return 1;

    while (sem <= 10) {
      DateTime periodEnd;

      if (sem.isOdd) {
        periodEnd = DateTime(periodStart.year + 1, 2, 15);
      } else {
        periodEnd = DateTime(periodStart.year, 9, 27);
      }

      final endInclusive = periodEnd.add(const Duration(days: 1));
      if (now.isBefore(endInclusive)) return sem;

      periodStart = endInclusive;
      sem++;
    }

    return 10;
  }

  int _computeSemesterFromEmail(String? email) {
    if (email == null) return 1;
    final admissionYear = _extractAdmissionYear(email);
    if (admissionYear == null) return 1;
    return _calculateSemester(admissionYear, DateTime.now());
  }

  Stream<int> _currentSemesterStream() {
    final user = AuthService().currentUser;
    if (user == null) return Stream<int>.value(1);

    return _db.collection('users').doc(user.uid).snapshots().map((snap) {
      final data = snap.data();

      // 1) try Firestore first
      final sem = data?['currentSemester'];
      if (sem is int && sem >= 1 && sem <= 10) return sem;

      // 2) fallback: compute locally from email
      return _computeSemesterFromEmail(user.email);
    });
  }

  // ✅ DEBUG check κάθε φορά που ανοίγει/επιστρέφει
  Future<void> _debugCheckBroadcastAndUpdateRewards() async {
    final user = AuthService().currentUser;
    if (user == null) return;

    // μόνο ο δικός σου λογαριασμός
    final email = (user.email ?? '').trim().toLowerCase();
    if (email != _debugEmail) return;

    final rewardService = RewardService();
    final bc = await rewardService.fetchChestBroadcast();
    if (bc == null) return;

    if (!bc.active) return;
    if (bc.seq < 0) return;

    // Αυτό από μόνο του είναι idempotent γιατί γράφει users.lastChestSeq transactionally
    await rewardService.ensureChestAvailableFromBroadcast(seq: bc.seq, xp: 50);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _debugCheckBroadcastAndUpdateRewards();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  void didPopNext() {
    // Επέστρεψες στο Roadmap
    _debugCheckBroadcastAndUpdateRewards();
  }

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
                  const CenteredTitleBar(title: 'Roadmap', showBack: true),
                  SizedBox(height: verticalGap),

                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: media.size.width * 0.55,
                        child: StreamBuilder<int>(
                          stream: _currentSemesterStream(),
                          initialData: 1,
                          builder: (context, snapshot) {
                            final currentSemester = snapshot.data ?? 1;
                            final rewardService = RewardService();

                            return StreamBuilder<
                              QuerySnapshot<Map<String, dynamic>>
                            >(
                              stream: rewardService.streamAvailableChests(),
                              builder: (context, snap) {
                                final map =
                                    <String, String>{}; // chestKey -> rewardId

                                if (snap.hasData) {
                                  for (final d in snap.data!.docs) {
                                    final data = d.data();
                                    final key =
                                        (data['chestKey'] as String?) ?? '';
                                    if (key.isNotEmpty) map[key] = d.id;
                                  }
                                }

                                return _RoadmapTrack(
                                  currentSemester: currentSemester,
                                  availableChestIdsByKey: map,
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),
    );
  }
}

enum RoadmapStepState { done, current, locked }

extension RoadmapStateX on RoadmapStepState {
  bool get isActive =>
      this == RoadmapStepState.done || this == RoadmapStepState.current;
}

class _RoadmapTrack extends StatelessWidget {
  final int currentSemester;
  final Map<String, String> availableChestIdsByKey;

  const _RoadmapTrack({
    required this.currentSemester,
    required this.availableChestIdsByKey,
  });

  RoadmapStepState _stateForStep(int step) {
    if (step < currentSemester) return RoadmapStepState.done;
    if (step == currentSemester) return RoadmapStepState.current;
    return RoadmapStepState.locked;
  }

  RoadmapStepState _rewardStateAfterStep(int stepUnlockedAfter) {
    if (currentSemester > stepUnlockedAfter) return RoadmapStepState.done;
    return RoadmapStepState.locked;
  }

  static const List<String> _order = [
    'after2',
    'after4',
    'after5',
    'after6',
    'after8',
  ];

  bool _isActiveInRoadmap(String chestKey) {
    final stepUnlockedAfter =
        int.tryParse(chestKey.replaceAll('after', '')) ?? 999;
    final st = _rewardStateAfterStep(stepUnlockedAfter);
    return st.isActive;
  }

  int _activeAvailableCount() {
    return availableChestIdsByKey.entries.where((e) {
      if (e.value.isEmpty) return false;
      return _isActiveInRoadmap(e.key);
    }).length;
  }

  String? _lastAvailableKey() {
    for (final k in _order.reversed) {
      final id = availableChestIdsByKey[k];
      if (id == null || id.isEmpty) continue;
      if (_isActiveInRoadmap(k)) return k;
    }
    return null;
  }

  bool _shouldGlow(String chestKey) {
    final id = availableChestIdsByKey[chestKey];
    final isAvailable = id != null && id.isNotEmpty;
    if (!isAvailable) return false;

    // first-login exception
    final firstLoginMode = _activeAvailableCount() > 1;
    if (firstLoginMode) return true;

    // normal mode: only last available glows
    final lastKey = _lastAvailableKey();
    return lastKey == chestKey;
  }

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
      padding: EdgeInsets.only(top: itemSpacing),
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: media.size.width * 0.06,
            vertical: itemSpacing * 0.35,
          ),
          decoration: null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 50),

              alignStep(
                _RoadmapPill(
                  step: 1,
                  state: _stateForStep(1),
                  showHat: currentSemester == 1,
                ),
                false,
              ),
              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 2,
                  state: _stateForStep(2),
                  showHat: currentSemester == 2,
                ),
                true,
              ),
              SizedBox(height: itemSpacing * 0.7),

              alignStep(
                _RoadmapChest(
                  state: _rewardStateAfterStep(2),
                  chestKey: 'after2',
                  rewardId: availableChestIdsByKey['after2'],
                  showglow: _shouldGlow('after2'),
                ),
                false,
              ),

              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 3,
                  state: _stateForStep(3),
                  showHat: currentSemester == 3,
                ),
                false,
              ),
              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 4,
                  state: _stateForStep(4),
                  showHat: currentSemester == 4,
                ),
                true,
              ),
              SizedBox(height: itemSpacing * 0.7),

              alignStep(
                _RoadmapChest(
                  state: _rewardStateAfterStep(4),
                  chestKey: 'after4',
                  rewardId: availableChestIdsByKey['after4'],
                  showglow: _shouldGlow('after4'),
                ),
                false,
              ),

              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 5,
                  state: _stateForStep(5),
                  showHat: currentSemester == 5,
                ),
                true,
              ),
              SizedBox(height: itemSpacing * 0.7),

              alignStep(
                _RoadmapChest(
                  state: _rewardStateAfterStep(5),
                  chestKey: 'after5',
                  rewardId: availableChestIdsByKey['after5'],
                  showglow: _shouldGlow('after5'),
                ),
                false,
              ),

              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 6,
                  state: _stateForStep(6),
                  showHat: currentSemester == 6,
                ),
                false,
              ),
              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapChest(
                  state: _rewardStateAfterStep(6),
                  chestKey: 'after6',
                  rewardId: availableChestIdsByKey['after6'],
                  showglow: _shouldGlow('after6'),
                ),
                false,
              ),

              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 7,
                  state: _stateForStep(7),
                  showHat: currentSemester == 7,
                ),
                true,
              ),
              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 8,
                  state: _stateForStep(8),
                  showHat: currentSemester == 8,
                ),
                false,
              ),
              SizedBox(height: itemSpacing * 0.7),

              alignStep(
                _RoadmapChest(
                  state: _rewardStateAfterStep(8),
                  chestKey: 'after8',
                  rewardId: availableChestIdsByKey['after8'],
                  showglow: _shouldGlow('after8'),
                ),
                true,
              ),

              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 9,
                  state: _stateForStep(9),
                  showHat: currentSemester == 9,
                ),
                false,
              ),
              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapPill(
                  step: 10,
                  state: _stateForStep(10),
                  showHat: currentSemester == 10,
                ),
                true,
              ),
              SizedBox(height: itemSpacing),

              alignStep(
                _RoadmapCertificate(
                  state: currentSemester == 10
                      ? RoadmapStepState.current
                      : RoadmapStepState.locked,
                ),
                false,
              ),
              SizedBox(height: itemSpacing),
            ],
          ),
        ),
      ),
    );
  }
}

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

    final String asset = state.isActive ? _pillActiveAsset : _pillInactiveAsset;

    return SizedBox(
      height: size * 1.6,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(asset, width: size, fit: BoxFit.contain),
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
          if (showHat)
            Align(
              alignment: Alignment.center,
              child: Transform.translate(
                offset: Offset(0, -size * 0.8),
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

class _RoadmapChest extends StatelessWidget {
  final RoadmapStepState state;
  final String chestKey;
  final String? rewardId;
  final bool showglow;

  const _RoadmapChest({
    required this.state,
    required this.chestKey,
    required this.rewardId,
    required this.showglow,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double size = media.size.width * 0.17;

    final bool isAvailable = rewardId != null && rewardId!.isNotEmpty;
    final bool canInteract = state.isActive && isAvailable && showglow;

    final String asset = state.isActive
        ? _chestActiveAsset
        : _chestInactiveAsset;
    final chestImage = Image.asset(asset, width: size, fit: BoxFit.contain);

    if (!canInteract) {
      return SizedBox(height: size * 1.2, child: chestImage);
    }

    return SizedBox(
      height: size * 1.2,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1.0),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOut,
        builder: (context, t, child) {
          return Transform.scale(
            scale: 0.95 + 0.05 * t,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.pinkAccent.withOpacity(0.25 + 0.25 * t),
                    blurRadius: 18 + 12 * t,
                    spreadRadius: 2 + 2 * t,
                  ),
                ],
              ),
              child: child,
            ),
          );
        },
        child: GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ChestOpenPage(rewardId: rewardId, debugMode: false),
              ),
            );
          },
          child: chestImage,
        ),
      ),
    );
  }
}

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
