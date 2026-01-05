// lib/place_detail_sheets.dart

import 'package:flutter/material.dart';
import 'restaurant.dart';
import 'library.dart';
import 'building.dart';
import '../globals/colors.dart';
import '../services/emoji_service.dart';
enum PlaceType { restaurant, centralLibrary, eceLibrary, building }

class PlaceBottomSheet extends StatelessWidget {
  final PlaceType type;
  final String title;
  final List<String>? levelNames;
  final List<String>? floorImages;
  final String? buildingImageAsset;
  final List<double>? buildingImageTransform;
  final double? coef;

  const PlaceBottomSheet({
    super.key,
    required this.type,
    required this.title,
    this.levelNames,
    this.floorImages,
    this.buildingImageAsset,
    this.buildingImageTransform,
    this.coef,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenHeight = media.size.height;
    // Παλιά λογική ύψους (για tablet / desktop / landscape)
    final double heightFactor = (666/screenHeight)* (coef ?? 0.92);

    // 👉 Σε μικρά κινητά: DraggableScrollableSheet + scrollable content
    

    // 👉 Σε tablet / desktop / landscape: ίδια συμπεριφορά με πριν
    return FractionallySizedBox(
      heightFactor: heightFactor,
      child: Container(
        decoration: const BoxDecoration(
          color: color5,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: color1.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildContent(context),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (type) {
      case PlaceType.restaurant:
        return RestaurantSheet(title: title);
      case PlaceType.centralLibrary:
        return LibrarySheet(
          title: title,
          subtitle: 'Open every working day from 9am to 8pm',
        );
      case PlaceType.eceLibrary:
        return LibrarySheet(
          title: title,
          subtitle: 'Open every working day from 9am to 6pm',
        );
      case PlaceType.building:
        return BuildingSheet(
          title: title,
          levelNames: levelNames ?? [],
          floorImages: floorImages ?? [],
          buildingImageAsset: buildingImageAsset,
          buildingImageTransform: buildingImageTransform ?? [0,0,1.0],
        );
    }
  }
}


// ---------------------- COMMON SMALL WIDGETS ----------------------

/// One open interval in a day, e.g. 08:00–14:00
class TimeRange {
  final TimeOfDay start;
  final TimeOfDay end;

  const TimeRange(this.start, this.end);

  /// Returns true if [now] is inside [start, end).
  /// Supports ranges that cross midnight (e.g. 22:00–02:00).
  bool contains(DateTime now) {
    final minutesNow = now.hour * 60 + now.minute;
    final startM = start.hour * 60 + start.minute;
    final endM = end.hour * 60 + end.minute;

    if (startM == endM) return false; // treat as closed

    // Normal same-day range: 08:00–20:00
    if (startM < endM) {
      return minutesNow >= startM && minutesNow < endM;
    }

    // Cross-midnight range: 22:00–02:00
    return minutesNow >= startM || minutesNow < endM;
  }

  String format() {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(start.hour)}:${two(start.minute)}–${two(end.hour)}:${two(end.minute)}';
  }
}

/// Weekly opening hours.
/// Map uses Dart's DateTime weekday: 1=Mon ... 7=Sun
class OpeningHours {
  final Map<int, List<TimeRange>> byWeekday;

  const OpeningHours(this.byWeekday);

  List<TimeRange> forDate(DateTime date) => byWeekday[date.weekday] ?? const [];

  bool isOpenAt(DateTime now) {
    // First, check today's ranges
    final todayRanges = forDate(now);
    if (todayRanges.any((r) => r.contains(now))) return true;

    // Also handle the case where we are after midnight, and yesterday had a cross-midnight range
    final yesterday = now.subtract(const Duration(days: 1));
    final yRanges = forDate(yesterday);
    // Only ranges that cross midnight could affect "today after midnight"
    final crossMidnight = yRanges.where((r) {
      final startM = r.start.hour * 60 + r.start.minute;
      final endM = r.end.hour * 60 + r.end.minute;
      return startM > endM;
    });

    return crossMidnight.any((r) => r.contains(now));
  }

  /// Next closing time today (if open now), otherwise next opening time.
  DateTime? nextChange(DateTime now) {
    final rangesToday = forDate(now);

    // If open now -> find nearest end among ranges that contain now
    final containing = rangesToday.where((r) => r.contains(now)).toList();
    if (containing.isNotEmpty) {
      DateTime endDt(TimeRange r) {
        final end = DateTime(now.year, now.month, now.day, r.end.hour, r.end.minute);
        // if crosses midnight, end is next day
        final startM = r.start.hour * 60 + r.start.minute;
        final endM = r.end.hour * 60 + r.end.minute;
        if (startM > endM) return end.add(const Duration(days: 1));
        return end;
      }

      containing.sort((a, b) => endDt(a).compareTo(endDt(b)));
      return endDt(containing.first);
    }

    // If closed now -> find next start in the coming 7 days
    for (int offset = 0; offset < 7; offset++) {
      final day = now.add(Duration(days: offset));
      final ranges = forDate(day);

      DateTime startDt(TimeRange r) =>
          DateTime(day.year, day.month, day.day, r.start.hour, r.start.minute);

      final candidates = ranges
          .map(startDt)
          .where((dt) => dt.isAfter(now))
          .toList()
        ..sort();

      if (candidates.isNotEmpty) return candidates.first;
    }

    return null;
  }

  static String weekdayLabel(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }
}

class StatusRow extends StatelessWidget {
  final OpeningHours hours;

  /// Optional: override "now" for testing
  final DateTime? debugNow;

  const StatusRow({
    super.key,
    required this.hours,
    this.debugNow,
  });

  void _showStatusSheet(BuildContext context, DateTime now) {
    final isOpen = hours.isOpenAt(now);
    final todayRanges = hours.forDate(now);
    final next = hours.nextChange(now);

    String two(int n) => n.toString().padLeft(2, '0');
    String fmtTime(DateTime dt) => '${two(dt.hour)}:${two(dt.minute)}';

    String todayText() {
      if (todayRanges.isEmpty) return 'Today: Closed';
      return 'Today: ${todayRanges.map((r) => r.format()).join('  •  ')}';
    }

    String nextText() {
      if (next == null) return '';
      return isOpen ? 'Closes at ${fmtTime(next)}' : 'Opens at ${fmtTime(next)}';
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          decoration: const BoxDecoration(
            color: color5,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: color1.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Text(
                isOpen ? 'Open now' : 'Closed now',
                style: const TextStyle(
                  color: color11,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                todayText(),
                style: TextStyle(color: color11.withOpacity(0.9), fontSize: 14),
              ),
              if (nextText().isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  nextText(),
                  style: TextStyle(color: color11.withOpacity(0.85), fontSize: 13),
                ),
              ],

              const SizedBox(height: 14),
              Divider(color: color11.withOpacity(0.25), height: 1),
              const SizedBox(height: 12),

              // Weekly schedule
              ...List.generate(7, (i) {
                final weekday = i + 1; // 1..7
                final ranges = hours.byWeekday[weekday] ?? const [];
                final right = ranges.isEmpty ? 'Closed' : ranges.map((r) => r.format()).join(', ');

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        OpeningHours.weekdayLabel(weekday),
                        style: const TextStyle(color: color11, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        right,
                        style: TextStyle(color: color11.withOpacity(0.9)),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 6),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = debugNow ?? DateTime.now();
    final isOpen = hours.isOpenAt(now);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showStatusSheet(context, now),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isOpen ? Colors.green.shade500 : Colors.red.shade400,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isOpen ? 'Open' : 'Closed',
                  style: const TextStyle(
                    color: color11,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.keyboard_arrow_down, color: color11, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PhotoRow extends StatelessWidget {
  final List<ImageProvider> images;

  const PhotoRow({
    super.key,
    required this.images,
  });

  void _openGallery(BuildContext context, int initialIndex) {
    showDialog(
      context: context,
      barrierDismissible: true, // tap έξω για κλείσιμο
      barrierColor: Colors.black.withOpacity(0.6),
      builder: (context) {
        final pageController = PageController(initialPage: initialIndex);

        return Center(
          child: FractionallySizedBox(
            widthFactor: 0.9,  // λίγο μικρότερο από full width
            heightFactor: 0.6, // και από height
            child: Material(
              color: Colors.transparent,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: PageView.builder(
                  controller: pageController,
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                    return Container(
                      color: Colors.black,
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: Image(
                          image: images[index],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Για το layout σου θεωρώ ότι έχεις 5 εικόνες.
    // Αν έχεις λιγότερες, βάλε checks ή άλλαξε το layout.
    return SizedBox(
      height: 130,
      child: Row(
        children: [
          _PhotoBox(
            isBig: true,
            image: images[0],
            onTap: () => _openGallery(context, 0),
          ),
          const SizedBox(width: 15),
          Column(
            children: [
              const SizedBox(height: 5),
              _PhotoBox(
                image: images[1],
                onTap: () => _openGallery(context, 1),
              ),
              const SizedBox(height: 5),
              _PhotoBox(
                image: images[2],
                onTap: () => _openGallery(context, 2),
              ),
            ],
          ),
          const SizedBox(width: 15),
          Column(
            children: [
              const SizedBox(height: 5),
              _PhotoBox(
                image: images[3],
                onTap: () => _openGallery(context, 3),
              ),
              const SizedBox(height: 5),
              _PhotoBox(
                image: images[4],
                onTap: () => _openGallery(context, 4),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoBox extends StatelessWidget {
  final bool isBig;
  final ImageProvider? image;
  final VoidCallback? onTap;

  const _PhotoBox({
    this.isBig = false,
    this.image,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isBig ? 160 : 60,
        height: isBig ? 120 : 56,
        decoration: BoxDecoration(
          color: color3.withOpacity(0.5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: image != null
              ? Image(
                  image: image!,
                  fit: BoxFit.cover,
                )
              : const Icon(
                  Icons.image,
                  size: 18,
                  color: color11,
                ),
        ),
      ),
    );
  }
}


class EmojiRow extends StatefulWidget {
  final String placeId; // e.g. "central_library" or "ece_library"
  const EmojiRow({super.key, required this.placeId});

  @override
  State<EmojiRow> createState() => _EmojiRowState();
}

class _EmojiRowState extends State<EmojiRow> {
  static const emojis = ['😞', '😕', '😐', '🙂', '😄'];
  final EmojiService _emojiService = EmojiService();

  int? _selectedIndex;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLast();
  }

  Future<void> _loadLast() async {
  final last = await _emojiService.getTodayLastEmojiIndex(widget.placeId);
  if (!mounted) return; // 🔥 CRITICAL
  setState(() {
    _selectedIndex = last;
    _loading = false;
  });
}

  Future<void> _onTap(int i) async {
    if (!mounted) return;
    setState(() => _selectedIndex = i);

    try {
      await _emojiService.logEmojiClick(
        placeId: widget.placeId,
        index: i,
        emoji: emojis[i],
      );
    } catch (_) {
      // ignore or show snackbar
    }
  }


  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 34,
        child: Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(emojis.length, (i) {
        final selected = _selectedIndex == i;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _onTap(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: selected ? color5.withOpacity(0.8) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: selected ? Border.all(color: color11.withOpacity(0.35), width: 1) : null,
            ),
            child: Text(emojis[i], style: TextStyle(fontSize: selected ? 30 : 26)),
          ),
        );
      }),
    );
  }
}
