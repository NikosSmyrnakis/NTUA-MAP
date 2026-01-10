import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:video_player/video_player.dart';

import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // kept (used in ChestBlankPage)

import '../services/auth_service.dart';
import '../services/reward_service.dart';
import '../services/notification_service.dart';

class ChestOpenPage extends StatefulWidget {
  final String? rewardId;

  /// Only for testing. If false, rewardId MUST be non-null/non-empty.
  final bool debugMode;

  /// So your bottom nav highlights the correct tab.
  final int navIndex;

  const ChestOpenPage({
    super.key,
    required this.rewardId,
    this.debugMode = false,
    this.navIndex = 0,
  });

  @override
  State<ChestOpenPage> createState() => _ChestOpenPageState();
}

class _ChestOpenPageState extends State<ChestOpenPage> {
  bool _opening = false;

  VideoPlayerController? _controller;
  bool _videoReady = false;
  bool _navigated = false;

  Timer? _navTimer;

  static const Duration _switchBeforeEnd = Duration(milliseconds: 500);
  static const Duration _fallbackAfterTap = Duration(milliseconds: 3500);

  int _pendingXp = 0;
  bool _pendingInApp = false;

  FirebaseFirestore get _db =>
      FirebaseFirestore.instanceFor(app: Firebase.app());

  @override
  void initState() {
    super.initState();
    _initVideo();
    _guardEntry();
  }

  void _guardEntry() {
    if (!widget.debugMode &&
        (widget.rewardId == null || widget.rewardId!.isEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showTopToast('Invalid chest access.');
        Navigator.of(context).pop();
      });
    }
  }

  Future<void> _initVideo() async {
    final controller = VideoPlayerController.asset(
      'assets/roadmap/chest_video_final_final_final.mp4',
    );

    await controller.initialize();
    controller.setLooping(false);

    controller.addListener(() {
      if (!mounted) return;
      if (_navigated) return;

      final v = controller.value;

      if (_opening && v.isInitialized && v.duration.inMilliseconds > 0) {
        final triggerAt = v.duration - _switchBeforeEnd;
        if (v.position >= triggerAt) {
          _onVideoFinished();
          return;
        }
      }

      if (_opening &&
          v.isInitialized &&
          !v.isPlaying &&
          v.duration.inMilliseconds > 0 &&
          v.position >= v.duration) {
        _onVideoFinished();
      }
    });

    if (!mounted) {
      controller.dispose();
      return;
    }

    setState(() {
      _controller = controller;
      _videoReady = true;
    });
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  void _scheduleNavigateToBlank() {
    if (_controller == null) return;

    _navTimer?.cancel();

    final d = _controller!.value.duration;
    Duration delay;

    if (d.inMilliseconds > 0) {
      final ms = d.inMilliseconds - _switchBeforeEnd.inMilliseconds;
      delay = Duration(milliseconds: ms < 0 ? 0 : ms);
    } else {
      delay = _fallbackAfterTap;
    }

    _navTimer = Timer(delay, () {
      if (!mounted || _navigated) return;
      _onVideoFinished();
    });
  }

  void _showTopToast(String msg) {
    if (!mounted) return;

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
      transitionBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    );

    Future.delayed(const Duration(seconds: 2), () {
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();
    });
  }

  Future<bool> _inAppEnabled(String uid) async {
    try {
      final snap = await _db.collection('users').doc(uid).get();
      return (snap.data()?['inappnotifications'] as bool?) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _openChest() async {
    if (_opening) return;
    if (!_videoReady || _controller == null) return;

    if (!widget.debugMode &&
        (widget.rewardId == null || widget.rewardId!.isEmpty)) {
      _showTopToast('Invalid chest access.');
      if (mounted) Navigator.of(context).pop();
      return;
    }

    setState(() => _opening = true);

    final user = AuthService().currentUser;
    if (user == null) {
      setState(() => _opening = false);
      _showTopToast('No user logged in');
      if (mounted) Navigator.pop(context);
      return;
    }

    try {
      int xp = 0;

      if (widget.debugMode) {
        xp = 5;
      } else {
        final rewardService = RewardService();
        final data = await rewardService.claimChest(widget.rewardId!);

        if (data == null) {
          _showTopToast('Chest already claimed.');
          if (mounted) Navigator.pop(context);
          return;
        }

        xp = 5;
      }

      if (xp > 0) {
        await _db.collection('users').doc(user.uid).set({
          'xp': FieldValue.increment(xp),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      try {
        final notif = NotificationService();
        await notif.addXpNotification(delta: xp, reason: 'Chest opened');
      } catch (_) {}

      _pendingXp = xp;
      _pendingInApp = await _inAppEnabled(user.uid);

      await _controller!.seekTo(Duration.zero);
      await _controller!.play();

      _scheduleNavigateToBlank();
    } catch (e) {
      _showTopToast('Error: $e');
      if (mounted) Navigator.pop(context);
    }
  }

  void _onVideoFinished() {
    if (!mounted) return;
    if (_navigated) return;
    _navigated = true;

    _navTimer?.cancel();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ChestBlankPage(
          xp: _pendingXp,
          showToast: _pendingInApp,
          navIndex: widget.navIndex,
        ),
      ),
    );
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
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: verticalGap * 3),

                  // ✅ Back button only (NO title)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      color: Colors.white,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),

                  SizedBox(height: verticalGap * 1.2),

                  Expanded(
                    child: Center(
                      child: GestureDetector(
                        onTap: _opening ? null : _openChest,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!_videoReady || _controller == null)
                              const SizedBox(
                                width: 220,
                                height: 220,
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            else
                              SizedBox(
                                width: 220,
                                child: AspectRatio(
                                  aspectRatio: _controller!.value.aspectRatio,
                                  child: VideoPlayer(_controller!),
                                ),
                              ),
                            const SizedBox(height: 14),

                            // ✅ Tap to open text below
                            Text(
                              _opening ? 'Opening...' : 'Tap to open',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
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
      bottomNavigationBar: CustomBottomNavBar(currentIndex: widget.navIndex),
    );
  }
}

class ChestBlankPage extends StatefulWidget {
  final int xp;
  final bool showToast;
  final int navIndex;

  const ChestBlankPage({
    super.key,
    required this.xp,
    required this.showToast,
    this.navIndex = 0,
  });

  @override
  State<ChestBlankPage> createState() => _ChestBlankPageState();
}

class _ChestBlankPageState extends State<ChestBlankPage> {
  final NotificationService _service = NotificationService();

  IconData _iconForType(String? type) {
    switch (type) {
      case 'xp':
        return Icons.bolt;
      case 'chest':
        return Icons.card_giftcard;
      case 'event':
        return Icons.event;
      case 'announcement':
        return Icons.campaign;
      default:
        return Icons.notifications;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.showToast) {
        _showTopToast('Chest opened! +${widget.xp} XP 🎉');
      }
    });
  }

  void _showTopToast(String msg) {
    if (!mounted) return;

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
      transitionBuilder: (_, anim, __, child) =>
          FadeTransition(opacity: anim, child: child),
    );

    Future.delayed(const Duration(seconds: 2), () {
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double pad = media.size.width * 0.06;
    final double verticalGap = media.size.height * 0.02;

    return Scaffold(
      backgroundColor: color3,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(pad, pad, pad, pad),
              child: Column(
                children: [
                  SizedBox(height: verticalGap * 3),

                  // keeps your title + back for history page
                  const CenteredTitleBar(title: 'History', showBack: true),

                  SizedBox(height: verticalGap * 1.2),

                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _service.streamMyNotifications(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final docs = snapshot.data!.docs;

                        return docs.isEmpty
                            ? Center(
                                child: Text(
                                  'No notifications yet.',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                itemCount: docs.length,
                                separatorBuilder: (_, __) => Divider(
                                  color: Colors.white.withOpacity(0.12),
                                  height: 16,
                                ),
                                itemBuilder: (context, i) {
                                  final data = docs[i].data();
                                  final title = (data['title'] ?? '') as String;
                                  final body = (data['body'] ?? '') as String;
                                  final read = (data['read'] ?? false) as bool;
                                  final type = data['type'] as String?;

                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        _iconForType(type),
                                        color: read
                                            ? Colors.white.withOpacity(0.45)
                                            : Colors.white.withOpacity(0.95),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              title.isEmpty
                                                  ? 'Notification'
                                                  : title,
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.95,
                                                ),
                                                fontWeight: read
                                                    ? FontWeight.w600
                                                    : FontWeight.w900,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              body,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.7,
                                                ),
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              );
                      },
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
      bottomNavigationBar: CustomBottomNavBar(currentIndex: widget.navIndex),
    );
  }
}
