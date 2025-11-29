// lib/place_detail_sheets.dart

import 'package:flutter/material.dart';
import 'colors.dart';

enum PlaceType {
  restaurant,
  centralLibrary,
  eceLibrary,
  building,
}

class PlaceBottomSheet extends StatelessWidget {
  final PlaceType type;
  final String title;

  const PlaceBottomSheet({
    super.key,
    required this.type,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
  final media = MediaQuery.of(context);
  final shortestSide = media.size.shortestSide;
  final screenHeight = media.size.height;
  final isLandscape = media.orientation == Orientation.landscape;
  final isTabletOrDesktop = shortestSide >= 835;

  // New condition: device is small AND portrait AND short height
  final bool isSmallPhone = !isTabletOrDesktop && !isLandscape && screenHeight < 700;

    // Παλιά λογική ύψους (για tablet / desktop / landscape)
    final double heightFactor =
        (isTabletOrDesktop || isLandscape) ? 0.9 : 0.55;

    // 👉 Σε μικρά κινητά: DraggableScrollableSheet + scrollable content
    if (isSmallPhone) {
      return DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.45,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return Container(
            decoration: const BoxDecoration(
              color: color5, // το ανοιχτό γαλαζο-πράσινο
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // μικρή "γραμμούλα" για drag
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
                // όλο το περιεχόμενο scrollable με το controller του sheet
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    child: _buildContent(context),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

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
            Expanded(
              child: _buildContent(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (type) {
      case PlaceType.restaurant:
        return _RestaurantSheet(title: title);
      case PlaceType.centralLibrary:
        return _LibrarySheet(
          title: title,
          subtitle: 'Open every working day from 9am to 8pm',
        );
      case PlaceType.eceLibrary:
        return _LibrarySheet(
          title: title,
          subtitle: 'Open every working day from 9am to 6pm',
        );
      case PlaceType.building:
        return _BuildingSheet(title: title);
    }
  }
}

// ---------------------- RESTAURANT ----------------------

class _RestaurantSheet extends StatefulWidget {
  final String title;

  const _RestaurantSheet({required this.title});

  @override
  State<_RestaurantSheet> createState() => _RestaurantSheetState();
}

class _RestaurantSheetState extends State<_RestaurantSheet> {
  final List<_FoodEntry> _history = [
    const _FoodEntry(time: '1:30 PM', text: 'Pasta with red sauce'),
    const _FoodEntry(time: '2:10 PM', text: 'Pita: spaghetti with minced meat'),
    const _FoodEntry(time: '3:15 PM', text: 'Chicken with rice'),
    const _FoodEntry(time: '4:05 PM', text: 'Greek salad with feta'),
    const _FoodEntry(time: '5:20 PM', text: 'Yogurt with fruits'),
  ];

  final ScrollController _scrollController = ScrollController();

  final List<String> _foodOptions = const [
    'Pasta with red sauce',
    'Pita: spaghetti with minced meat',
    'Chicken with rice',
    'Greek salad with feta',
    'Yogurt with fruits',
    'Omelette with veggies',
    'Sandwich with turkey',
  ];

  String? _selectedFood;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StatusRow(isOpen: true),
        const SizedBox(height: 8),
        Center(
          child: Text(
            widget.title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color11,
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Food history
        const Text(
          'Food History:',
          style: TextStyle(
            color: color11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color3.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SizedBox(
            // περίπου 3 γραμμές ύψος αλλά scrollable
            height: 70,
            child: ListView.builder(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              itemCount: _history.length,
              itemBuilder: (context, index) {
                final entry = _history[index];
                return _HistoryRow(time: entry.time, text: entry.text);
              },
            ),
          ),
        ),
        const SizedBox(height: 16),

        // What food did you have?
        Row(
          children: [
            const Expanded(
              child: Text(
                'What food did you have?',
                style: TextStyle(
                  color: color11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color3.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedFood,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.expand_more,
                      color: color11,
                      size: 18,
                    ),
                    hint: const Text(
                      'Value',
                      style: TextStyle(color: color11),
                    ),
                    items: _foodOptions
                        .map(
                          (food) => DropdownMenuItem<String>(
                            value: food,
                            child: Text(
                              food,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: color11),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedFood = value;
                      });
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: color2,
                foregroundColor: color11,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _onSharePressed,
              child: const Text('Share'),
            ),
          ],
        ),

        const SizedBox(height: 16),
        const _PhotoRow(),
      ],
    );
  }

  void _onSharePressed() {
    if (_selectedFood == null) {
      return;
    }

    final now = TimeOfDay.now();
    final formattedTime =
        MaterialLocalizations.of(context).formatTimeOfDay(now);

    setState(() {
      _history.add(
        _FoodEntry(time: formattedTime, text: _selectedFood!),
      );
    });

    // Μετά το rebuild, κάνε scroll στο κάτω μέρος
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }
}

class _FoodEntry {
  final String time;
  final String text;

  const _FoodEntry({required this.time, required this.text});
}

class _HistoryRow extends StatelessWidget {
  final String time;
  final String text;

  const _HistoryRow({required this.time, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Text(
            time,
            style: const TextStyle(
              color: color11,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: color11,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------- LIBRARY ----------------------

class _LibrarySheet extends StatelessWidget {
  final String title;
  final String subtitle;

  const _LibrarySheet({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StatusRow(isOpen: true),
        const SizedBox(height: 8),
        Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color11,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.star, size: 18, color: color10),
              Icon(Icons.star, size: 18, color: color10),
              Icon(Icons.star, size: 18, color: color10),
              Icon(Icons.star, size: 18, color: color10),
              Icon(Icons.star_border, size: 18, color: color10),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            subtitle,
            style: const TextStyle(
              color: color11,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _PhotoRow(),
        const SizedBox(height: 16),
        const Text(
          'Were there seats to sit?',
          style: TextStyle(
            color: color11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        const _EmojiRow(),
      ],
    );
  }
}

// ---------------------- BUILDING ----------------------

class _BuildingSheet extends StatelessWidget {
  final String title;

  const _BuildingSheet({required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StatusRow(isOpen: true),
        const SizedBox(height: 8),
        Center(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color11,
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Center(
          child: Text(
            'School: Electrical Engineering',
            style: TextStyle(
              color: color11,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const _PhotoRow(),
        const SizedBox(height: 16),
        const Text(
          'Floor Plan',
          style: TextStyle(
            color: color11,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (_) => const _BuildingFloorPlanSheet(),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color3.withOpacity(0.3),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _LevelRow(levelText: 'Level 03'),
                      _LevelRow(levelText: 'Level 02'),
                      _LevelRow(levelText: 'Level 01'),
                      _LevelRow(levelText: 'Level 00'),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 70,
                  height: 100,
                  decoration: BoxDecoration(
                    color: color2.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.apartment,
                      color: color11,
                      size: 40,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LevelRow extends StatelessWidget {
  final String levelText;

  const _LevelRow({required this.levelText});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            levelText,
            style: const TextStyle(color: color11),
          ),
          const Icon(Icons.chevron_right, color: color11, size: 20),
        ],
      ),
    );
  }
}

class _BuildingFloorPlanSheet extends StatelessWidget {
  const _BuildingFloorPlanSheet();

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.55,
      child: Container(
        decoration: const BoxDecoration(
          color: color4,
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
            const Text(
              'Floor Plan',
              style: TextStyle(
                color: color11,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: color2.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.domain,
                      color: color11,
                      size: 60,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------- COMMON SMALL WIDGETS ----------------------

class _StatusRow extends StatelessWidget {
  final bool isOpen;

  const _StatusRow({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isOpen ? Colors.green.shade500 : Colors.red.shade400,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            isOpen ? 'Open' : 'Closed',
            style: const TextStyle(color: color11, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _PhotoRow extends StatelessWidget {
  const _PhotoRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: Row(
        children: [
          _PhotoBox(isBig: true),
          const SizedBox(width: 15),
          Column(
            children: const [
              SizedBox(height: 5),
              _PhotoBox(),
              SizedBox(height: 5),
              _PhotoBox(),
            ],
          ),
          const SizedBox(width: 15),
          Column(
            children: const [
              SizedBox(height: 5),
              _PhotoBox(),
              SizedBox(height: 5),
              _PhotoBox(),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoBox extends StatelessWidget {
  final bool isBig;

  const _PhotoBox({this.isBig = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isBig ? 160 : 60,
      height: isBig ? 120 : 56,
      decoration: BoxDecoration(
        color: color3.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.image,
        size: 18,
        color: color11,
      ),
    );
  }
}

class _EmojiRow extends StatelessWidget {
  const _EmojiRow();

  @override
  Widget build(BuildContext context) {
    const emojis = ['😞', '😕', '😐', '🙂', '😄'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: emojis
          .map(
            (e) => Text(
              e,
              style: const TextStyle(fontSize: 26),
            ),
          )
          .toList(),
    );
  }
}
