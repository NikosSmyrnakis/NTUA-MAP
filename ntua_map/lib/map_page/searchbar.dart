import 'package:flutter/material.dart';
import '../colors.dart';
import 'map_page.dart';
import 'place_detail_sheets.dart';
// Dummy data for the keywords and their corresponding screens
class Keyword {
  final String name;
  final String screenName;
  final PlaceBottomSheet halfscreen;

  Keyword({required this.name, required this.screenName, required this.halfscreen });
}

class SearchBarClass extends StatefulWidget {
  const SearchBarClass();

  @override
  State<SearchBarClass> createState() => SearchBarClassState();
}

class SearchBarClassState extends State<SearchBarClass> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode(); // For managing focus
  final List<Keyword> _keywords = [
    Keyword(name: 'Room 1.1.1', screenName: 'Floor1', halfscreen: PlaceBottomSheet(type: PlaceType.building, title: 'Room 1.1.1')),
    Keyword(name: 'Central Library', screenName: 'LibraryScreen', halfscreen: PlaceBottomSheet(type: PlaceType.centralLibrary, title: 'Central Library')),
    Keyword(name: 'ECE Library', screenName: 'EceLibraryScreen', halfscreen: PlaceBottomSheet(type: PlaceType.eceLibrary, title: 'ECE Library')),
    Keyword(name: 'Restaurant', screenName: 'RestaurantScreen', halfscreen: PlaceBottomSheet(type: PlaceType.restaurant, title: 'Restaurant')),
    // Add more keywords as needed
  ];

  List<Keyword> _filteredKeywords = [];
  bool _isOptionsVisible = false; // To control visibility of suggestions

  @override
  void initState() {
    super.initState();
    _filteredKeywords = _keywords; // Initially show all keywords
  }

  void _filterKeywords(String query) {
    setState(() {
      _filteredKeywords = _keywords
          .where((keyword) =>
              keyword.name.toLowerCase().contains(query.toLowerCase()))
          .toList();
      _isOptionsVisible = _filteredKeywords.isNotEmpty; // Show options only if there are results
    });
  }

  void _onKeywordSelected(Keyword keyword) {
    _dismissOptions();
    _controller.clear();
    debugPrint('Selected keyword: ${keyword.name}, Screen: ${keyword.screenName}, Halfscreen: ${keyword.halfscreen}');
    // Here you can navigate to the corresponding screen if needed
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => keyword.halfscreen,
    );
  }

  void _dismissOptions() {
    setState(() {
      _isOptionsVisible = false;
    });
    _focusNode.unfocus(); // Close the keyboard when tapping outside
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: GestureDetector(
        onTap: _dismissOptions, // Dismiss options when tapping outside
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color2.withOpacity(0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.search, color: color1),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode, // Attach the focus node
                      onChanged: _filterKeywords, // Filter on text change
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: color1),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                      style: const TextStyle(color: color11),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: color1.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Z',
                      style: TextStyle(
                        color: color11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.menu, color: color1),
                  const SizedBox(width: 8),
                  const Icon(Icons.mic, color: color1),
                ],
              ),
              const SizedBox(height: 8),
              // Show options only if the search bar has focus and matches are found
              if (_isOptionsVisible)
                ..._filteredKeywords.map((keyword) {
                  return ListTile(
                    title: Text(keyword.name),
                    onTap: () => _onKeywordSelected(keyword),
                  );
                }).toList(),
              if (_isOptionsVisible && _filteredKeywords.isEmpty)
                const Center(child: Text('No results found')),
            ],
          ),
        ),
      ),
    );
  }
}