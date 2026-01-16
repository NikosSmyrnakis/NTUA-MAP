import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class EceEvent {
  final String id; // newsEventId
  final DateTime? displayedDate;
  final String displayedDateRaw;

  final String title;
  final String textPreview;
  final String? location;

  final String? thumbnail;
  final bool isNews;

  const EceEvent({
    required this.id,
    required this.displayedDate,
    required this.displayedDateRaw,
    required this.title,
    required this.textPreview,
    required this.location,
    required this.thumbnail,
    required this.isNews,
  });

  String? get thumbnailUrl {
    if (thumbnail == null) return null;
    final t = thumbnail!.trim();
    if (t.isEmpty) return null;
    return 'https://www.ece.ntua.gr/api/files/$t';
  }

  String get detailsUrl {
    return 'https://www.ece.ntua.gr/el/newsEventDetails/$id';
  }

  factory EceEvent.fromJson(Map<String, dynamic> m) {
    final rawDate = (m['displayedDate'] ?? '').toString();
    final dt = DateTime.tryParse(rawDate);

    return EceEvent(
      id: (m['newsEventId'] ?? '').toString(),
      displayedDate: dt,
      displayedDateRaw: rawDate,
      title: (m['title'] ?? '').toString(),
      textPreview: (m['textPreview'] ?? '').toString(),
      location: m['location']?.toString(),
      thumbnail: m['thumbnail']?.toString(),
      isNews: (m['isNews'] ?? 0).toString() == '1',
    );
  }

  factory EceEvent.fromFirestore(String id, Map<String, dynamic> m) {
    final rawDate = (m['displayedDateRaw'] ?? '').toString();
    final dt = (m['displayedDate'] is Timestamp)
        ? (m['displayedDate'] as Timestamp).toDate()
        : DateTime.tryParse(rawDate);

    return EceEvent(
      id: id,
      displayedDate: dt,
      displayedDateRaw: rawDate,
      title: (m['title'] ?? '').toString(),
      textPreview: (m['textPreview'] ?? '').toString(),
      location: m['location']?.toString(),
      thumbnail: m['thumbnail']?.toString(),
      isNews: (m['isNews'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'textPreview': textPreview,
      'location': location,
      'thumbnail': thumbnail,
      'isNews': isNews,
      'displayedDateRaw': displayedDateRaw,
      if (displayedDate != null)
        'displayedDate': Timestamp.fromDate(displayedDate!),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

class EceEventsService {
  static const String _base = 'https://www.ece.ntua.gr';

  // ✅ Firestore (default app)
  static FirebaseFirestore get _db =>
      FirebaseFirestore.instanceFor(app: Firebase.app());

  static CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('ece_events');

  // -----------------------------
  // 1) HTTP fetch (μόνο για mobile sync)
  // -----------------------------
  static Future<List<EceEvent>> fetchEventsFromHttp({
    bool flag = false,
    int limit = 25,
  }) async {
    final uri = Uri.parse('$_base/api/newsEvents/$flag');

    // ⚠️ NO web proxy here: this is intended to run on mobile
    final res = await http
        .get(
          uri,
          headers: const {
            'Accept': 'application/json',
            'User-Agent': 'Mozilla/5.0 (Flutter)',
          },
        )
        .timeout(const Duration(seconds: 12));

    if (res.statusCode != 200) {
      throw Exception('ECE events API failed: HTTP ${res.statusCode}');
    }

    final body = utf8.decode(res.bodyBytes, allowMalformed: true);
    final decoded = jsonDecode(body);

    if (decoded is! List) {
      throw Exception('Unexpected JSON: expected List');
    }

    final events = <EceEvent>[];
    for (final item in decoded) {
      if (item is Map) {
        final e = EceEvent.fromJson(item.cast<String, dynamic>());
        if (e.id.isNotEmpty && e.title.trim().isNotEmpty) {
          events.add(e);
        }
      }
    }

    events.sort((a, b) {
      final ad = a.displayedDate;
      final bd = b.displayedDate;
      if (ad == null && bd == null) return 0;
      if (ad == null) return 1;
      if (bd == null) return -1;
      return bd.compareTo(ad);
    });

    if (events.length > limit) return events.take(limit).toList();
    return events;
  }

  // -----------------------------
  // 2) Sync to Firestore (mobile only, 1/day)
  // -----------------------------
  static Future<void> syncEventsToFirestore({
    bool flag = false,
    int limit = 60,
  }) async {
    if (kIsWeb) return; // ✅ do nothing on web

    final events = await fetchEventsFromHttp(flag: flag, limit: limit);

    final batch = _db.batch();
    for (final e in events) {
      final doc = _col.doc(e.id);
      batch.set(doc, e.toFirestore(), SetOptions(merge: true));
    }
    // also store a "last sync" marker
    batch.set(_db.collection('app_meta').doc('ece_events'), {
      'lastSyncAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await batch.commit();
  }

  // -----------------------------
  // 3) Fetch from Firestore (web + mobile)
  // -----------------------------
  static Future<List<EceEvent>> fetchEventsFromFirestore({
    int limit = 25,
  }) async {
    final qs = await _col
        .orderBy('displayedDate', descending: true)
        .limit(limit)
        .get();

    final out = <EceEvent>[];
    for (final d in qs.docs) {
      out.add(EceEvent.fromFirestore(d.id, d.data()));
    }
    return out;
  }

  // -----------------------------
  // 4) "Once per day" guard (no extra package)
  // -----------------------------
  static Future<void> syncOncePerDayIfNeeded() async {
    if (kIsWeb) return;

    try {
      final meta = await _db.collection('app_meta').doc('ece_events').get();
      final ts = meta.data()?['lastSyncAt'];
      if (ts is Timestamp) {
        final last = ts.toDate();
        final now = DateTime.now();
        if (now.difference(last) < const Duration(hours: 24)) {
          return; // ✅ already synced in last 24h
        }
      }
    } catch (_) {
      // ignore and try sync
    }

    await syncEventsToFirestore(flag: false, limit: 60);
  }
}
