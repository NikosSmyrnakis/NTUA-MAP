import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'auth_service.dart';

class NotificationService {
  final FirebaseFirestore _db = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
  );

  String? get _uid => AuthService().currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? _myNotifsRef() {
    final uid = _uid;
    if (uid == null) return null;
    return _db.collection('users').doc(uid).collection('notifications');
  }

  // // ✅ Reads notification toggles from /users/{uid}
  // Future<Map<String, bool>> _getUserNotifPrefs() async {
  //   final uid = _uid;
  //   if (uid == null) {
  //     return {
  //       'inappnotifications': false,
  //       'popupnotifications': false,
  //       'updatenotifications': false,
  //     };
  //   }

  //   try {
  //     final doc = await _db.collection('users').doc(uid).get();
  //     final data = doc.data();

  //     return {
  //       'inappnotifications': (data?['inappnotifications'] as bool?) ?? false,
  //       'popupnotifications': (data?['popupnotifications'] as bool?) ?? false,
  //       'updatenotifications': (data?['updatenotifications'] as bool?) ?? false,
  //     };
  //   } catch (_) {
  //     // If rules/network fail, default to OFF to avoid writing.
  //     return {
  //       'inappnotifications': false,
  //       'popupnotifications': false,
  //       'updatenotifications': false,
  //     };
  //   }
  // }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamMyNotifications() {
    final ref = _myNotifsRef();
    if (ref == null) {
      return const Stream.empty();
    }
    return ref.orderBy('createdAt', descending: true).snapshots();
  }

  // Stream<QuerySnapshot<Map<String, dynamic>>> streamXpNotifications() {
  //   final ref = _myNotifsRef();
  //   if (ref == null) return const Stream.empty();

  //   return ref
  //       .where('type', isEqualTo: 'xp')
  //       .orderBy('createdAt', descending: true)
  //       .snapshots();
  // }

  Stream<int> streamUnreadCount() {
    final ref = _myNotifsRef();
    if (ref == null) return Stream<int>.value(0);

    return ref
        .where('read', isEqualTo: false)
        .snapshots()
        .map((snap) => snap.size);
  }

  Future<void> markAsRead(String notifId) async {
    final ref = _myNotifsRef();
    if (ref == null) return;
    await ref.doc(notifId).update({'read': true});
  }

  Future<void> markAllAsRead() async {
    final ref = _myNotifsRef();
    if (ref == null) return;

    final unread = await ref.where('read', isEqualTo: false).get();
    final batch = _db.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  Future<void> addNotification({
    required String type, // xp/chest/event/announcement
    required String title,
    required String body,
    String? route,
    Map<String, dynamic>? routeArgs,
    int? xpDelta,
  }) async {
    final ref = _myNotifsRef();
    if (ref == null) return;

    // final prefs = await _getUserNotifPrefs();

    await ref.add({
      'type': type,
      'title': title,
      'body': body,
      'createdAt': FieldValue.serverTimestamp(),
      'read': false,
      'route': route,
      'routeArgs': routeArgs,
      'xpDelta': xpDelta,
    });
  }

  Future<void> addXpNotification({
    required int delta,
    required String reason,
  }) async {
    await addNotification(
      type: 'xp',
      title: 'XP +$delta',
      body: reason,
      route: '/profile',
      xpDelta: delta,
    );
  }

  Future<void> addChestNotification({required String chestName}) async {
    await addNotification(
      type: 'chest',
      title: 'New chest available',
      body: chestName,
      route: '/roadmap',
    );
  }
}
