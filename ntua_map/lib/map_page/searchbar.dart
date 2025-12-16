import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../globals/colors.dart';
import 'SearchKeys.dart';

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

  List<Keyword> _filteredKeywords = [];
  bool _isOptionsVisible = false;

  // Flag to track if we are interacting with the results (dragging/holding)
  bool _isInteractingWithResults = false;

  String _norm(String s) {
    final lower = s.toLowerCase();
    return lower
        .replaceAll('ά', 'α')
        .replaceAll('έ', 'ε')
        .replaceAll('ή', 'η')
        .replaceAll('ί', 'ι')
        .replaceAll('ΐ', 'ι')
        .replaceAll('ό', 'ο')
        .replaceAll('ύ', 'υ')
        .replaceAll('ΰ', 'υ')
        .replaceAll('ς', 'σ')
        .replaceAll('ώ', 'ω');
  }

  @override
  void initState() {
    super.initState();
    _filteredKeywords = keywordsList;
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
    // If we are actively scrolling/dragging, ignore focus loss so results don't vanish
    if (_isInteractingWithResults) return;

    Future.delayed(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      if (_isInteractingWithResults) return;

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
      final q = _norm(query);
      setState(() {
        _filteredKeywords =
            keywordsList.where((k) => _norm(k.name).contains(q)).toList();
        _isOptionsVisible = _focusNode.hasFocus && _filteredKeywords.isNotEmpty;
      });
    } else {
      setState(() {
        _filteredKeywords = keywordsList;
        _isOptionsVisible = _focusNode.hasFocus;
      });
    }
  }

  void _onKeywordSelected(Keyword keyword) {
    // We are making a selection, so we reset the interaction flag to allow dismissal
    _isInteractingWithResults = false;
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

    // Dismiss options and clear text before showing the sheet
    _dismissOptions();
    _controller.clear();

    // Reverted to showModalBottomSheet to keep original appearance/behavior
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => keyword.halfscreen,
    );
  }

  void _dismissOptions() {
    if (mounted) {
      // Unfocus closes the keyboard
      _focusNode.unfocus();
      setState(() {
        _isOptionsVisible = false;
        _isInteractingWithResults = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const int maxVisibleResults = 5;
    const double tileHeight = 56.0;

    final double maxListHeight = MediaQuery.of(context).size.height * 0.5;

    final int visibleCount = _filteredKeywords.length > maxVisibleResults
        ? maxVisibleResults
        : _filteredKeywords.length;

    final double calculatedHeight = visibleCount * tileHeight;
    final double finalHeight = calculatedHeight < maxListHeight
        ? calculatedHeight
        : maxListHeight;

    // TapRegion detects taps OUTSIDE the search bar to dismiss it
    return TapRegion(
      onTapOutside: (event) {
        if (_isOptionsVisible || _focusNode.hasFocus) {
          _dismissOptions();
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color1.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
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
                // Listener + GestureDetector ensures scrolling doesn't close the list
                Listener(
                  onPointerDown: (_) => _isInteractingWithResults = true,
                  child: GestureDetector(
                    onVerticalDragStart: (_) => _isInteractingWithResults = true,
                    child: SizedBox(
                      height: finalHeight,
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        itemCount: _filteredKeywords.length,
                        itemBuilder: (context, index) {
                          final keyword = _filteredKeywords[index];
                          return ListTile(
                            dense: true,
                            title: Text(
                              keyword.name,
                              style: const TextStyle(color: color2),
                            ),
                            onTap: () => _onKeywordSelected(keyword),
                          );
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}