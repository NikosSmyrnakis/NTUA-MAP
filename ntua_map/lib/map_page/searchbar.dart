import 'package:flutter/material.dart';
import '../globals/colors.dart';
import 'place_detail_sheets.dart';
import 'building.dart';

// Dummy data for the keywords and their corresponding screens
class Keyword {
  final String name;
  final Widget halfscreen;

  Keyword({required this.name, required this.halfscreen});
}

class SearchBarClass extends StatefulWidget {
  const SearchBarClass({super.key});

  @override
  State<SearchBarClass> createState() => SearchBarClassState();
}

class SearchBarClassState extends State<SearchBarClass> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode(); // For managing focus
  static const _floor1 = BuildingFloorPlanSheet(
    title: 'floor 1',
    floorImage: 'ECE1.png',
  );
  final List<Keyword> _keywords = [
    Keyword(name: 'Room 1.1.1', halfscreen: _floor1),
    Keyword(
      name: 'Central Library',
      halfscreen: const PlaceBottomSheet(
        type: PlaceType.centralLibrary,
        title: 'Central Library',
      ),
    ),
    Keyword(
      name: 'ECE Library',
      halfscreen: const PlaceBottomSheet(
        type: PlaceType.eceLibrary,
        title: 'ECE Library',
      ),
    ),
    Keyword(
      name: 'Restaurant',
      halfscreen: const PlaceBottomSheet(
        type: PlaceType.restaurant,
        title: 'Restaurant',
      ),
    ),
    Keyword(
      name: 'New Building Electrical and Computer Engineering (ECE)',
      halfscreen: const PlaceBottomSheet(
        type: PlaceType.building,
        title: 'New Building ECE',
        levelNames: ['Level 00', 'Level 01', 'Level 02', 'Level 03'],
        floorImages: ['ECE0.png', 'ECE1.png', 'ECE2.png', 'ECE3.png'],
      ),
    ),
    // Add more keywords as needed
  ];

  List<Keyword> _filteredKeywords = [];
  bool _isOptionsVisible = false; // To control visibility of suggestions

  // START FIX: Focus Management Setup

  @override
  void initState() {
    super.initState();
    _filteredKeywords = _keywords;

    // 1. Add listener to the FocusNode to track when the field is active
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    // 2. Clean up resources
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    // 3. When focus is gained/lost, recalculate visibility
    Future.delayed(const Duration(milliseconds: 150), () {
      setState(() {
        if (_focusNode.hasFocus) {
          // If the TextField gains focus, re-filter/show results
          _filterKeywords(_controller.text);
        } else {
          // If focus is lost (tap outside), hide the options immediately
          _isOptionsVisible = false;
        }
      });
    });
  }
  // END FIX

  void _filterKeywords(String query) {
    if (query.isNotEmpty) {
      setState(() {
        _filteredKeywords = _keywords
            .where(
              (keyword) =>
                  keyword.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList();
        // FIX: Visibility now relies on focus AND filter results
        _isOptionsVisible = _focusNode.hasFocus && _filteredKeywords.isNotEmpty;
      });
    }
  }

  void _onKeywordSelected(Keyword keyword) {
    // 1. Hide the options and keyboard first
    _dismissOptions();
    _controller.clear();

    debugPrint(
      'Selected keyword: ${keyword.name}, Halfscreen: ${keyword.halfscreen}',
    );

    // 2. Open the half-screen sheet
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => keyword.halfscreen,
    );
  }

  void _dismissOptions() {
    // This function hides the options by removing focus, which triggers _onFocusChange
    setState(() {
      // If focus is lost (tap outside), hide the options immediately
      _isOptionsVisible = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      // The outer GestureDetector correctly handles the 'tap outside' event by calling _dismissOptions,
      // which triggers unfocusing.
      child: GestureDetector(
        onTap: _dismissOptions,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color1.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Row(
                children: [
                  const SizedBox(height: 16),
                  const Icon(Icons.search, color: color2),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode, // Attached listener here
                      onChanged: _filterKeywords,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: color2),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                      style: const TextStyle(color: color2),
                    ),
                  ),
                  const Icon(Icons.mic, color: color2),
                ],
              ),
              const SizedBox(height: 8),

              // Show options only if the search bar has focus and matches are found
              if (_isOptionsVisible)
                // FIX: Added a Column wrapper around suggestions for proper layout
                Column(
                  children: [
                    ..._filteredKeywords.map((keyword) {
                      return ListTile(
                        title: Text(
                          keyword.name,
                          style: const TextStyle(color: color2),
                        ),
                        onTap: () => _onKeywordSelected(keyword),
                      );
                    }).toList(),
                    if (_filteredKeywords.isEmpty)
                      const Center(child: Text('No results found')),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
