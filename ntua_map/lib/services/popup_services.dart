import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import 'auth_service.dart';

class PopupService {
  final FirebaseFirestore _db = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
  );

  Future<bool> _popupEnabled() async {
    final user = AuthService().currentUser;
    if (user == null) return false;

    try {
      final snap = await _db.collection('users').doc(user.uid).get();
      return (snap.data()?['popupnotifications'] as bool?) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> showChestPopupIfEnabled(
    BuildContext context, {
    required String rewardId,
    required VoidCallback onOpen,
  }) async {
    final ok = await _popupEnabled();
    if (!ok) return;

    if (!context.mounted) return;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'chest_popup',
      transitionDuration: const Duration(milliseconds: 180),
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.card_giftcard, color: Colors.white),
                      const SizedBox(width: 10),
                      const Text(
                        'Chest available!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context, rootNavigator: true).pop();
                          onOpen();
                        },
                        child: const Text('OPEN'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
