import 'dart:convert';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;

class EceEvent {
  final String title;
  final String dateLabel; // κρατάμε string για robustness
  final String url;

  const EceEvent({
    required this.title,
    required this.dateLabel,
    required this.url,
  });
}

class EceEventsService {
  static const String _base = 'https://www.ece.ntua.gr';
  static const String _eventsPath = '/el/school/events';

  /// Fetch list from /el/school/events and parse anchors that point to newsEventDetails.
  static Future<List<EceEvent>> fetchEvents({int limit = 30}) async {
    final uri = Uri.parse('$_base$_eventsPath');

    final res = await http.get(
      uri,
      headers: const {'Accept': 'text/html,application/xhtml+xml'},
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to fetch ECE events. HTTP ${res.statusCode}');
    }

    final doc = html.parse(utf8.decode(res.bodyBytes));

    // The events list contains links to /el/newsEventDetails/<uuid>
    final anchors = doc.querySelectorAll('a[href*="newsEventDetails"]');

    final out = <EceEvent>[];

    for (final a in anchors) {
      final href = a.attributes['href'];
      if (href == null || href.trim().isEmpty) continue;

      final absoluteUrl = href.startsWith('http') ? href : '$_base$href';

      final rawText = a.text.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (rawText.isEmpty) continue;

      // Many list items end with "· <date>" (e.g. "· 9η Ιαν, 2026").
      // We'll split on "·" and treat last part as date label when present.
      final parts = rawText
          .split('·')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      String dateLabel = '';
      String mainText = rawText;

      if (parts.length >= 2) {
        dateLabel = parts.last;
        mainText = parts.sublist(0, parts.length - 1).join(' · ');
      }

      // Clean title from long previews like "Title:" / "Abstract:" that sometimes appear.
      var title = mainText;
      title = title.split('Title:').first.trim();
      title = title.split('Abstract:').first.trim();

      // Optional: shorten super-long titles
      if (title.length > 140) {
        title = '${title.substring(0, 140).trim()}…';
      }

      out.add(EceEvent(title: title, dateLabel: dateLabel, url: absoluteUrl));

      if (out.length >= limit) break;
    }

    // De-duplicate by URL (sometimes duplicates appear)
    final seen = <String>{};
    final unique = <EceEvent>[];
    for (final e in out) {
      if (seen.add(e.url)) unique.add(e);
    }

    return unique;
  }
}
