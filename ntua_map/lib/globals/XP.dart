import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../globals/colors.dart';
import '../services/auth_service.dart';
import '../settings/profile.dart';
import '../settings/roadmap.dart';
// import '../settings/history_page.dart';

class HeaderRow extends StatelessWidget {
  const HeaderRow({super.key});

  FirebaseFirestore get _db =>
      FirebaseFirestore.instanceFor(app: Firebase.app());

  Stream<int> _xpStream() {
    final user = AuthService().currentUser;
    if (user == null) return Stream<int>.value(0);

    return _db.collection('users').doc(user.uid).snapshots().asyncMap((
      snap,
    ) async {
      final data = snap.data();

      // ✅ Αν δεν υπάρχει doc ή λείπει το xp -> αρχικοποίησέ το στη βάση
      final hasXp = (data != null && data['xp'] is int);
      if (!snap.exists || !hasXp) {
        await snap.reference.set({
          'xp': 0,
          'email': user.email,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        return 0;
      }

      return data['xp'] as int;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _xpStream(),
      initialData: 0,
      builder: (context, snapshot) {
        final xp = snapshot.data ?? 0;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfilePage()),
                  );
                },
                onLongPress: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RoadmapPage()),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: color1.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: color1),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'XP:$xp',
                        style: const TextStyle(
                          color: color8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.person, color: color11, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// ✅ shared widget για να δείχνεις το ΙΔΙΟ XP (από DB) σε άλλα σημεία
class XpValueText extends StatelessWidget {
  final TextStyle? style;
  const XpValueText({super.key, this.style});

  FirebaseFirestore get _db =>
      FirebaseFirestore.instanceFor(app: Firebase.app());

  Stream<int> _xpStream() {
    final user = AuthService().currentUser;
    if (user == null) return Stream<int>.value(0);

    return _db.collection('users').doc(user.uid).snapshots().asyncMap((
      snap,
    ) async {
      final data = snap.data();
      final hasXp = (data != null && data['xp'] is int);

      if (!snap.exists || !hasXp) {
        await snap.reference.set({
          'xp': 0,
          'email': user.email,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        return 0;
      }

      return data['xp'] as int;
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _xpStream(),
      initialData: 0,
      builder: (context, snapshot) {
        final xp = snapshot.data ?? 0;
        return Text('$xp', style: style);
      },
    );
  }
}
