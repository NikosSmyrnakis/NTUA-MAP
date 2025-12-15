import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../globals/colors.dart';
import 'place_detail_sheets.dart';
import 'building.dart';

// Dummy data for the keywords and their corresponding screens
class Keyword {
  final String name;
  final Widget halfscreen;
  final String building;

  Keyword({
    required this.building,
    required this.name,
    required this.halfscreen,
  });
}

class SearchBarClass extends StatefulWidget {
  final List<Map<String, dynamic>> places;
  final void Function(LatLng point) onPlaceSelected;

  const SearchBarClass({
    super.key,
    required this.places,
    required this.onPlaceSelected,
  });

  @override
  State<SearchBarClass> createState() => SearchBarClassState();
}

class SearchBarClassState extends State<SearchBarClass> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  static const _floor1 = BuildingFloorPlanSheet(
    title: 'floor 1',
    floorImage: 'ECE1.png',
  );

  final List<Keyword> _keywords = [
    Keyword(building: 'New Building ECE', name: 'Room 1.1.1', halfscreen: _floor1),
    Keyword(
      building: 'Central Library',
      name: 'Central Library',
      halfscreen: const PlaceBottomSheet(
        type: PlaceType.centralLibrary,
        title: 'Central Library',
      ),
    ),
    Keyword(
      building: 'Library ECE',
      name: 'Library ECE',
      halfscreen: const PlaceBottomSheet(
        type: PlaceType.eceLibrary,
        title: 'Library ECE',
      ),
    ),
    Keyword(
      building: 'Central Restaurant',
      name: 'Restaurant',
      halfscreen: const PlaceBottomSheet(
        type: PlaceType.restaurant,
        title: 'Restaurant',
      ),
    ),
    Keyword(
      building: 'New Building ECE',
      name: 'New Building Electrical and Computer Engineering (ECE)',
      halfscreen: const PlaceBottomSheet(
        type: PlaceType.building,
        title: 'New Building ECE',
        levelNames: ['Level 00', 'Level 01', 'Level 02', 'Level 03'],
        floorImages: ['ECE0.png', 'ECE1.png', 'ECE2.png', 'ECE3.png'],
      ),
    ),
  ];

  List<Keyword> _filteredKeywords = [];
  bool _isOptionsVisible = false;

  @override
  void initState() {
    super.initState();
    _filteredKeywords = _keywords;
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      setState(() {
        if (_focusNode.hasFocus) {
          _filterKeywords(_controller.text);
        } else {
          _isOptionsVisible = false;
        }
      });
    });
  }

  void _filterKeywords(String query) {
    if (query.isNotEmpty) {
      setState(() {
        _filteredKeywords = _keywords
            .where((k) => k.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
        _isOptionsVisible = _focusNode.hasFocus && _filteredKeywords.isNotEmpty;
      });
    }
  }

  void _onKeywordSelected(Keyword keyword) {
    debugPrint('Selected keyword: ${keyword.building}');

    final Map<String, dynamic>? match =
        widget.places.cast<Map<String, dynamic>?>().firstWhere(
              (p) =>
                  (p?['title'] as String?)?.toLowerCase() ==
                  keyword.building.toLowerCase(),
              orElse: () => null,
            );

    if (match != null) {
      final loc = match['location'];
      if (loc is LatLng) {
        widget.onPlaceSelected(loc);
      }
    }

    _dismissOptions();
    _controller.clear();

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
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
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
                  const Icon(Icons.search, color: color2),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      onChanged: _filterKeywords,
                      decoration: const InputDecoration(
                        hintText: 'Search',
                        hintStyle: TextStyle(color: color2),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      style: const TextStyle(color: color2),
                    ),
                  ),
                  const Icon(Icons.mic, color: color2),
                ],
              ),
              const SizedBox(height: 8),
              if (_isOptionsVisible)
                Column(
                  children: _filteredKeywords.map((keyword) {
                    return ListTile(
                      title: Text(
                        keyword.name,
                        style: const TextStyle(color: color2),
                      ),
                      onTap: () => _onKeywordSelected(keyword),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
