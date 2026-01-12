import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'reward_service.dart';
// import 'notification_service.dart';
import 'toast_serial.dart';

class chestnotificationService {
  chestnotificationService._();
  static final chestnotificationService instance = chestnotificationService._();

  GlobalKey<NavigatorState>? _navigatorKey;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _broadcastSub;

  String? _uid;
  int _lastBroadcastSeq = -1;

  void init({required GlobalKey<NavigatorState> navigatorKey}) {
    _navigatorKey = navigatorKey;
  }

  void startForUser(User user) {
    if (_uid == user.uid) return; // idempotent
    stop();

    _uid = user.uid;
    _listenBroadcastChestCheck();
  }

  void stop() {
    _broadcastSub?.cancel();
    _broadcastSub = null;

    _uid = null;
    _lastBroadcastSeq = -1; // ✅ reset όταν κάνεις logout / αλλάζει user
  }

  // ✅ Χτίζει/ενημερώνει chest reward για αυτόν τον χρήστη
  Future<bool> _ensureChestForThisUser(int seq) async {
    final uid = _uid;
    if (uid == null) return false;

    // Διαβάζουμε currentSemester από users/{uid}
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    final data = userDoc.data();
    final currentSemester = (data?['currentSemester'] is int)
        ? data!['currentSemester'] as int
        : null;

    // Αν δεν υπάρχει currentSemester -> δεν κάνουμε τίποτα
    if (currentSemester == null || currentSemester <= 1) return false;

    final prevSem = currentSemester - 1;
    final targetKey = 'after$prevSem';

    const allowedKeys = {'after2', 'after4', 'after5', 'after6', 'after8'};
    if (!allowedKeys.contains(targetKey)) return false;

    // ✅ δημιουργείς/κάνεις upsert reward doc για τον χρήστη
    await RewardService().upsertBroadcastChest(
      chestKey: targetKey,
      broadcastSeq: seq,
      xp: 50,
    );
    return true;
  }

  Future<bool> _inAppEnabled(String uid) async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    final data = snap.data();
    return (data?['inappnotifications'] as bool?) ?? false;
  }

  void _listenBroadcastChestCheck() {
    _broadcastSub = FirebaseFirestore.instance
        .collection('broadcasts')
        .doc('chest_check')
        .snapshots()
        .listen((doc) async {
          if (!doc.exists) return;

          final data = doc.data();
          if (data == null) return;

          final bool active = (data['active'] == true);
          final int seq = (data['seq'] is int) ? data['seq'] as int : -1;
          final String message =
              (data['message'] as String?) ?? 'Time to check for chest!';

          if (!active) return;
          if (seq <= _lastBroadcastSeq) return;

          _lastBroadcastSeq = seq;
          final uid = _uid;
          if (uid == null) return;
          // 1) φτιάξε chest μόνο αν γίνεται για τον user
          final created = await _ensureChestForThisUser(seq);
          if (!created) return;

          // 2) respect toggle (inappnotifications)
          final inApp = await _inAppEnabled(uid);
          if (!inApp) return; // ✅ OFF → ούτε γράφει inbox ούτε toast

          // 3) γράψε inbox
          await FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .collection('notifications')
              .doc('chest_$seq')
              .set({
                'type': 'chest',
                'title': 'Chest available!',
                'body': message,
                'createdAt': FieldValue.serverTimestamp(),
                'read': false,
                'route': '/roadmap',
                'routeArgs': null,
                'xpDelta': null,
              }, SetOptions(merge: true));

          // 4) toast (μπαίνει ήδη σε σειρά με ToastSerial)

          // // ✅ Φτιάχνεις/κάνεις upsert το chest για ΤΟΝ ΣΥΓΚΕΚΡΙΜΕΝΟ χρήστη
          // await _ensureChestForThisUser(seq);
          // final uid = _uid;
          // if (uid != null) {
          //   await FirebaseFirestore.instance
          //       .collection('users')
          //       .doc(uid)
          //       .collection('notifications')
          //       .doc('chest_$seq') // ✅ σταθερό id -> δεν διπλομπαίνει
          //       .set({
          //         'type': 'chest',
          //         'title': 'Chest available!',
          //         'body': message,
          //         'createdAt': FieldValue.serverTimestamp(),
          //         'read': false,
          //         'route': '/roadmap',
          //         'routeArgs': null,
          //         'xpDelta': null,
          //       }, SetOptions(merge: true));
          // }

          _showTopToast(
            title: 'Chest available!',
            message: message,
            onTap: () => _navigatorKey?.currentState?.pushNamed('/roadmap'),
          );
        });
  }

  void _showTopToast({
    required String title,
    required String message,
    VoidCallback? onTap,
  }) {
    ToastSerial.enqueue(
      () => _presentTopToast(title: title, message: message, onTap: onTap),
    );
  }

  Future<void> _presentTopToast({
    required String title,
    required String message,
    VoidCallback? onTap,
  }) async {
    final navigator = _navigatorKey?.currentState;
    if (navigator == null) return;

    final overlay = navigator.overlay;
    if (overlay == null) return;

    final done = Completer<void>();
    late OverlayEntry entry;

    void finish() {
      if (!done.isCompleted) done.complete();
    }

    entry = OverlayEntry(
      builder: (context) {
        return _TopToast(
          title: title,
          message: message,
          onTap: () {
            entry.remove();
            onTap?.call();
            finish();
          },
          onClose: () {
            entry.remove();
            finish();
          },
        );
      },
    );

    overlay.insert(entry);

    // περίμενε να κλείσει (είτε μόνο του είτε με Χ είτε tap)
    await done.future;

    // μικρό κενό για να μη δείχνει “κολλητό”
    await Future.delayed(const Duration(milliseconds: 120));
  }
}

// -------------------- UI: TOP TOAST --------------------

class _TopToast extends StatefulWidget {
  final String title;
  final String message;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _TopToast({
    required this.title,
    required this.message,
    required this.onTap,
    required this.onClose,
  });

  @override
  State<_TopToast> createState() => _TopToastState();
}

class _TopToastState extends State<_TopToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<Offset> _slide;

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      reverseDuration: const Duration(milliseconds: 180),
    );

    _slide = Tween<Offset>(
      begin: const Offset(0, -1.1),
      end: const Offset(0, 0),
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));

    _c.forward();

    _timer = Timer(const Duration(seconds: 4), () async {
      await _c.reverse();
      widget.onClose();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: _slide,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Material(
              elevation: 10,
              borderRadius: BorderRadius.circular(14),
              color: Colors.black.withOpacity(0.88),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: widget.onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.card_giftcard,
                        color: Colors.white,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.message,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: () async {
                          await _c.reverse();
                          widget.onClose();
                        },
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
