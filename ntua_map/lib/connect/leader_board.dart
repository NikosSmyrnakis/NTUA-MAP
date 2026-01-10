import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/XP.dart';
import '../globals/titles.dart';
import '../globals/fonts.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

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
                  const CenteredTitleBar(title: 'Board', showBack: true),
                  SizedBox(height: verticalGap),
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: media.size.width * 0.7,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // ✅ Podium ΕΞΩ από το card, πίσω και πιο ψηλά
                            Positioned(
                              top:
                                  -media.size.height *
                                  0.06, // ρύθμισε το ύψος εδώ
                              left: 0,
                              right: 0,
                              child: const _Podium(),
                            ),

                            // ✅ Το card από πάνω
                            Positioned(
                              top: media.size.height * 0.082, // height<<<<
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: const _LeaderboardCard(),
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

class _LeaderboardCard extends StatelessWidget {
  const _LeaderboardCard();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;

    return Container(
      decoration: BoxDecoration(
        color: color12,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: media.size.width * 0.05, // podium fram size
        vertical: media.size.height * 0.02,
      ),
      child: const _ScoreList(),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium();

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double barWidth = media.size.width * 0.15;
    final double barBaseHeight = media.size.height * 0.07;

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
              child: Text(label, style: bubblyNumberTextStyle(color: color11)),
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
          buildBar(label: '2', heightFactor: 1.6, color: color7),
          buildBar(label: '1', heightFactor: 2.0, color: color1),
          buildBar(label: '3', heightFactor: 1.4, color: color13),
        ],
      ),
    );
  }
}

class _ScoreListSkeleton extends StatelessWidget {
  const _ScoreListSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(7, (index) {
        final rank = index + 1;
        return _ScoreRowSkeleton(rank: rank, highlighted: false);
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
              Text(rank.toString(), style: smallTextStyle(color: color8)),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: highlighted
                      ? Container(
                          height: rowHeight * 0.7,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color8, width: 1.2),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: media.size.width * 0.12,
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(),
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

class LeaderboardUser {
  final String uid;
  final String name;
  final int xp;
  final String email; // ✅ NEW

  const LeaderboardUser({
    required this.uid,
    required this.name,
    required this.xp,
    required this.email, // ✅ NEW
  });
}

class _ScoreList extends StatelessWidget {
  const _ScoreList();

  Stream<List<LeaderboardUser>> _streamTopUsers() {
    return FirebaseFirestore.instance
        .collection('users')
        .orderBy('xp', descending: true)
        .snapshots()
        .map((snap) {
          return snap.docs.map((d) {
            final data = d.data();

            final rawXp = data['xp'];
            final xp = (rawXp is num)
                ? rawXp.toInt()
                : int.tryParse('$rawXp') ?? 0;

            final uid = (data['uid'] ?? d.id).toString();

            // ✅ NEW: email used for highlighting the logged-in user
            final email = (data['email'] ?? '').toString().toLowerCase();

            return LeaderboardUser(
              uid: uid,
              name: (data['displayName'] ?? data['name'] ?? 'User').toString(),
              xp: xp,
              email: email,
            );
          }).toList();
        });
  }

  @override
  Widget build(BuildContext context) {
    final myEmail = FirebaseAuth.instance.currentUser?.email
        ?.toLowerCase(); // ✅ NEW

    return StreamBuilder<List<LeaderboardUser>>(
      stream: _streamTopUsers(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Leaderboard error:\n${snapshot.error}',
              textAlign: TextAlign.center,
              style: smallTextStyle(color: color8),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _ScoreListSkeleton();
        }

        final users = snapshot.data ?? const <LeaderboardUser>[];
        if (users.isEmpty) {
          return Center(
            child: Text('No users yet.', style: smallTextStyle(color: color8)),
          );
        }

        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final rank = index + 1;
            final u = users[index];

            // ✅ FIX: highlight by email instead of uid (because doc id != auth uid)
            final highlighted =
                (myEmail != null && myEmail.isNotEmpty && u.email == myEmail);

            return _ScoreRow(
              rank: rank,
              name: u.name,
              xp: u.xp,
              highlighted: highlighted,
            );
          },
        );
      },
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final int rank;
  final String name;
  final int xp;
  final bool highlighted;

  const _ScoreRow({
    required this.rank,
    required this.name,
    required this.xp,
    required this.highlighted,
  });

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
              Text(rank.toString(), style: smallTextStyle(color: color8)),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: rowHeight * 0.7,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: highlighted
                        ? Border.all(color: color8, width: 1.2)
                        : null,
                  ),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: smallTextStyle(color: color8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: media.size.width * 0.16,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text('$xp', style: smallTextStyle(color: color8)),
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
