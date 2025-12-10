// ---------------------- LIBRARY ----------------------
import 'package:flutter/material.dart';
import '../globals/colors.dart';
import 'place_detail_sheets.dart';

class LibrarySheet extends StatefulWidget {
  final String title;
  final String subtitle;

  const LibrarySheet({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  State<LibrarySheet> createState() => _LibrarySheetState();
}

class _LibrarySheetState extends State<LibrarySheet> {
  // 0 = Central Library, 1 = Library ECE
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Αρχικό index με βάση το title που στέλνεις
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
    final String title =
        _currentIndex == 0 ? 'Central Library' : 'Library ECE';
    final String subtitle =
        _currentIndex == 0 ? 'Main NTUA library' : 'ECE department library';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusRow(isOpen: true),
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
                  /*const Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.star, size: 18, color: color10),
                      Icon(Icons.star, size: 18, color: color10),
                      Icon(Icons.star, size: 18, color: color10),
                      Icon(Icons.star, size: 18, color: color10),
                      Icon(Icons.star_border, size: 18, color: color10),
                    ],
                    
                  ),
                  */
                  const SizedBox(height: 4),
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

        // ---------- PHOTOS ΑΝΑΛΟΓΑ ΜΕ ΤΗ ΒΙΒΛΙΟΘΗΚΗ ----------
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
        else if (title == 'Library ECE')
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
        const EmojiRow(),
      ],
    );
  }
}
