import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart';
import '../globals/fonts.dart';

import '../services/notification_service.dart';

class NotificationsInboxPage extends StatelessWidget {
  NotificationsInboxPage({super.key});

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
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;

    return Scaffold(
      backgroundColor: color13,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04),
              child: Column(
                children: [
                  SizedBox(height: verticalGap * 3),
                  const CenteredTitleBar(title: 'Inbox', showBack: true),
                  SizedBox(height: verticalGap),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => _service.markAllAsRead(),
                      child: Text('Mark all as read', style: smallTextStyle()),
                    ),
                  ),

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
                        if (docs.isEmpty) {
                          return Center(
                            child: Text(
                              'No notifications yet.',
                              style: mediumTextStyle(color: color8),
                            ),
                          );
                        }

                        return ListView.separated(
                          itemCount: docs.length,
                          separatorBuilder: (_, __) =>
                              const Divider(color: color8),
                          itemBuilder: (context, i) {
                            final doc = docs[i];
                            final data = doc.data();

                            final title = (data['title'] ?? '') as String;
                            final body = (data['body'] ?? '') as String;
                            final read = (data['read'] ?? false) as bool;
                            final type = data['type'] as String?;
                            final route = data['route'] as String?;
                            final routeArgs = data['routeArgs'];

                            return ListTile(
                              leading: Icon(
                                _iconForType(type),
                                color: read ? color8 : color1,
                              ),
                              title: Text(
                                title,
                                style: mediumTextStyle(color: color8).copyWith(
                                  fontWeight: read
                                      ? FontWeight.w500
                                      : FontWeight.w800,
                                ),
                              ),
                              subtitle: Text(body, style: smallTextStyle()),
                              onTap: () async {
                                // mark as read
                                if (!read) {
                                  await _service.markAsRead(doc.id);
                                }

                                // optional navigation
                                if (route != null && route.isNotEmpty) {
                                  Navigator.pushNamed(
                                    context,
                                    route,
                                    arguments: routeArgs,
                                  );
                                }
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // TEST κουμπί (βγάλε το μετά)
                  SizedBox(height: verticalGap * 0.5),
                  SizedBox(
                    width: double.infinity,
                    height: media.size.height * 0.06,
                    child: ElevatedButton(
                      onPressed: () {
                        _service.addXpNotification(
                          delta: 5,
                          reason: 'Test XP scan',
                        );
                      },
                      child: const Text('TEST: Add XP notification'),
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
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }
}
