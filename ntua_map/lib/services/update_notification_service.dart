import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'toast_serial.dart';

class UpdateNotificationService {
  UpdateNotificationService._();
  static final UpdateNotificationService instance =
      UpdateNotificationService._();

  final FirebaseFirestore _db = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
  );

  GlobalKey<NavigatorState>? _navigatorKey;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _sub;

  String? _uid;

  void init({required GlobalKey<NavigatorState> navigatorKey}) {
    _navigatorKey = navigatorKey;
  }

  void startForUser(User user) {
    if (_uid == user.uid) return;
    stop();

    _uid = user.uid;
    _listenAppUpdate();
  }

  void stop() {
    _sub?.cancel();
    _sub = null;
    _uid = null;
  }

  void _listenAppUpdate() {
    _sub = _db.collection('broadcasts').doc('app_update').snapshots().listen((
      doc,
    ) async {
      if (!doc.exists) return;
      final data = doc.data();
      if (data == null) return;

      final bool active = (data['active'] == true);
      if (!active) return;

      final int seq = (data['seq'] is int) ? data['seq'] as int : -1;
      if (seq <= 0) return;

      final String title = (data['title'] as String?) ?? 'Update available!';
      final String message =
          (data['message'] as String?) ?? 'A new version is available.';

      final uid = _uid;
      if (uid == null) return;

      // 1) read user last seen seq + preference
      final userRef = _db.collection('users').doc(uid);
      final userSnap = await userRef.get();
      final userData = userSnap.data();

      final int lastSeen = (userData?['lastUpdateSeq'] is int)
          ? userData!['lastUpdateSeq'] as int
          : -1;

      if (seq <= lastSeen) return; // ✅ δεν ξανατρέχει σε restart

      // (προαιρετικό) respect toggle updatenotifications
      final bool updatesEnabled =
          (userData?['updatenotifications'] as bool?) ?? false;
      final bool inAppEnabled =
          (userData?['inappnotifications'] as bool?) ?? false;
      // 2) mark as seen (ώστε να μην ξαναπετάξει σε restart)
      await userRef.set({'lastUpdateSeq': seq}, SetOptions(merge: true));

      // 3) γράψε inbox notification (μόνο αν είναι enabled)
      if (updatesEnabled) {
        await userRef
            .collection('notifications')
            .doc('update_$seq') // ✅ σταθερό id
            .set({
              'type': 'update',
              'title': title,
              'body': message,
              'createdAt': FieldValue.serverTimestamp(),
              'read': false,
              'route': null,
              'routeArgs': null,
              'xpDelta': null,
            }, SetOptions(merge: true));

        // 4) in-app toast (αν το θες) — αλλιώς σβήστο
        if (updatesEnabled && inAppEnabled) {
          _showTopToast(title: title, message: message, onTap: () {});
        }
      }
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
        return SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Material(
                elevation: 10,
                borderRadius: BorderRadius.circular(14),
                color: Colors.black.withOpacity(0.88),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    if (entry.mounted) entry.remove();
                    onTap?.call();
                    finish();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.system_update,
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
                                title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                message,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          onPressed: () {
                            if (entry.mounted) entry.remove();
                            finish();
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
        );
      },
    );

    overlay.insert(entry);

    // auto close
    Future.delayed(const Duration(seconds: 4), () {
      if (entry.mounted) entry.remove();
      finish();
    });

    // περίμενε να κλείσει πριν επιτραπεί το επόμενο toast
    await done.future;

    // μικρό gap για να μη δείχνει κολλητό
    await Future.delayed(const Duration(milliseconds: 120));
  }
}
