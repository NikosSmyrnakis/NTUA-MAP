import 'package:flutter/material.dart';

import '../globals/colors.dart';
// import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart';

import '../services/notification_service.dart';

import 'package:cloud_firestore/cloud_firestore.dart';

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
      // case 'chest':
      //   return Icons.card_giftcard;
      // case 'event':
      //   return Icons.event;
      // case 'announcement':
      //   return Icons.campaign;
      // case 'update':
      //   return Icons.system_update;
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

  String _fmtTs(dynamic ts) {
    if (ts is! Timestamp) return '';
    final d = ts.toDate();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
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
                  const CenteredTitleBar(title: 'XP History', showBack: true),

                  SizedBox(height: verticalGap * 1.2),

                  Expanded(
                    child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: _service
                          .streamMyNotifications(), //XpNotifications(),//MyNotifications(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final allDocs = snapshot.data!.docs;
                        final docs = allDocs
                            .where((d) => (d.data()['type'] as String?) == 'xp')
                            .toList();
                        return docs.isEmpty
                            ? Center(
                                child: Text(
                                  'No XP history yet.',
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
                                  final createdAt = data['createdAt'];
                                  final createdStr = _fmtTs(createdAt);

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
                                            if (createdStr.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                createdStr,
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withOpacity(0.55),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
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
      // bottomNavigationBar: CustomBottomNavBar(currentIndex: widget.navIndex),
    );
  }
}

/// ✅ Simple wrapper ώστε να μπορείς να ανοίγεις History από το XP bubble
/// χωρίς να χρειάζεσαι xp/showToast κάθε φορά.
class HistoryPage extends StatelessWidget {
  final int navIndex;

  const HistoryPage({super.key, this.navIndex = 0});

  @override
  Widget build(BuildContext context) {
    return ChestBlankPage(xp: 0, showToast: false, navIndex: navIndex);
  }
}
