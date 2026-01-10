import 'dart:convert';
import 'package:http/http.dart' as http;

class EceEvent {
  final String id; // newsEventId
  final DateTime? displayedDate;
  final String displayedDateRaw;

  final String title;
  final String textPreview;
  final String? location;

  final String? thumbnail; // path-ish string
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
    // sometimes it looks like: "<id>%2Ffile.png"
    // safest: leave it as relative if it’s empty.
    if (thumbnail == null) return null;
    final t = thumbnail!.trim();
    if (t.isEmpty) return null;

    // In many setups files are served from /api/files/<thumbnail>
    // If this doesn't load in your app, we'll adjust after quick check.
    return 'https://www.ece.ntua.gr/api/files/$t';
  }

  String get detailsUrl {
    // Most likely details page:
    // https://www.ece.ntua.gr/el/newsEventDetails/<newsEventId>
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
}

class EceEventsService {
  static const String _base = 'https://www.ece.ntua.gr';

  static Future<List<EceEvent>> fetchEvents({
    bool flag = false, // false = events (από το endpoint που βρήκες)
    int limit = 25,
  }) async {
    final uri = Uri.parse('$_base/api/newsEvents/$flag');

    final res = await http.get(
      uri,
      headers: const {
        'Accept': 'application/json',
        'User-Agent': 'Mozilla/5.0 (Flutter)',
      },
    );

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
      if (item is Map<String, dynamic>) {
        final e = EceEvent.fromJson(item);
        if (e.id.isNotEmpty && e.title.trim().isNotEmpty) {
          events.add(e);
        }
      } else if (item is Map) {
        final e = EceEvent.fromJson(item.cast<String, dynamic>());
        if (e.id.isNotEmpty && e.title.trim().isNotEmpty) {
          events.add(e);
        }
      }
    }

    // sort by date desc when possible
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
}
