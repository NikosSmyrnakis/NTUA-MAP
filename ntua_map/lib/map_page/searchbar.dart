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

  // NEW: normalize Greek tonos so ά == α, έ == ε, etc.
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
      final q = _norm(query);
      setState(() {
        _filteredKeywords =
            keywordsList.where((k) => _norm(k.name).contains(q)).toList();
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
    const int maxVisibleResults = 5;
    const double tileHeight = 56.0;
    final int visibleCount = _filteredKeywords.length > maxVisibleResults
        ? maxVisibleResults
        : _filteredKeywords.length;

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
                SizedBox(
                  height: visibleCount * tileHeight,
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
            ],
          ),
        ),
      ),
    );
  }
}
