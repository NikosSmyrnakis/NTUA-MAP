// ---------------------- LIBRARY ----------------------
import 'package:flutter/material.dart';
import '../globals/colors.dart';
import 'place_detail_sheets.dart';

class LibrarySheet extends StatefulWidget {
  final String title;
  final String subtitle;

  const LibrarySheet({super.key, required this.title, required this.subtitle});

  @override
  State<LibrarySheet> createState() => _LibrarySheetState();
}

class _LibrarySheetState extends State<LibrarySheet> {
  // 0 = Central Library, 1 = Library ECE
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initial index based on the title passed in
    if (widget.title == 'Library ECE') {
      _currentIndex = 1;
    } else {
      _currentIndex = 0;
    }
  }

  void _goPrev() {
    setState(() {
      _currentIndex = (_currentIndex - 1) % 2;
      if (_currentIndex < 0) _currentIndex += 2;
    });
  }

  void _goNext() {
    setState(() {
      _currentIndex = (_currentIndex + 1) % 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final String title = _currentIndex == 0 ? 'Central Library' : 'Library ECE';
    final String subtitle = _currentIndex == 0
        ? 'Main NTUA library'
        : 'ECE department library';

    // ✅ FIXED: correct if/else (Central vs ECE)
    final OpeningHours hours;
    if (title == "Library ECE") {
      hours = const OpeningHours({
        DateTime.monday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 18, minute: 0),
          ),
        ],
        DateTime.tuesday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 18, minute: 0),
          ),
        ],
        DateTime.wednesday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 18, minute: 0),
          ),
        ],
        DateTime.thursday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 18, minute: 0),
          ),
        ],
        DateTime.friday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 18, minute: 0),
          ),
        ],
        DateTime.saturday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 18, minute: 0),
          ),
        ],
        DateTime.sunday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 18, minute: 0),
          ),
        ],
      });
    } else {
      // default to Library ECE (covers the "not assigned" case)
      hours = const OpeningHours({
        DateTime.monday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 20, minute: 0),
          ),
        ],
        DateTime.tuesday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 20, minute: 0),
          ),
        ],
        DateTime.wednesday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 20, minute: 0),
          ),
        ],
        DateTime.thursday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 20, minute: 0),
          ),
        ],
        DateTime.friday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 20, minute: 0),
          ),
        ],
        DateTime.saturday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 20, minute: 0),
          ),
        ],
        DateTime.sunday: [
          TimeRange(
            TimeOfDay(hour: 9, minute: 0),
            TimeOfDay(hour: 20, minute: 0),
          ),
        ],
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusRow(hours: hours),
        const SizedBox(height: 8),

        // ---------- TOP ROW WITH ARROWS + TITLE ----------
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _goPrev,
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: color11,
                size: 18,
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color11,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: color11, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: _goNext,
              icon: const Icon(
                Icons.arrow_forward_ios,
                color: color11,
                size: 18,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // ---------- PHOTOS ----------
        if (title == 'Central Library')
          const PhotoRow(
            images: [
              AssetImage('assets/CentralLibrary/image1.jpg'),
              AssetImage('assets/CentralLibrary/image2.jpg'),
              AssetImage('assets/CentralLibrary/image3.jpg'),
              AssetImage('assets/CentralLibrary/image4.jpg'),
              AssetImage('assets/CentralLibrary/image5.jpg'),
            ],
          )
        else
          const PhotoRow(
            images: [
              AssetImage('assets/ECELibrary/image1.jpg'),
              AssetImage('assets/ECELibrary/image2.jpg'),
              AssetImage('assets/ECELibrary/image3.jpg'),
              AssetImage('assets/ECELibrary/image4.jpg'),
              AssetImage('assets/ECELibrary/image5.jpg'),
            ],
          ),

        const SizedBox(height: 16),

        const Text(
          'Were there seats to sit?',
          style: TextStyle(color: color11, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),

        // ✅ FIXED: no const + add key so it resets/loads per library
        if (title == 'Central Library')
          const EmojiRow(
            key: ValueKey('central_library'),
            placeId: "central_library",
          ),
        if (title == 'Library ECE')
          const EmojiRow(key: ValueKey('ece_library'), placeId: "ece_library"),
      ],
    );
  }
}
