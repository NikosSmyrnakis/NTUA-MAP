import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:async';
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

  // Speech-to-text
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _speechAvailable = false;
  bool _isListening = false;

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
    _initSpeech();
  }

  Timer? _autoStopTimer;

  Future<void> _stopListening() async {
    _autoStopTimer?.cancel();
    _autoStopTimer = null;

    if (_isListening) {
      await _speech.stop();
    }

    if (!mounted) return;
    setState(() => _isListening = false);
  }


  Future<void> _initSpeech() async {
    final ok = await _speech.initialize(
      onError: (e) {
        if (!mounted) return;
        setState(() => _isListening = false);
        debugPrint("Speech error: $e");
      },
      onStatus: (s) {
        // statuses: listening, notListening, done, etc.
        if (!mounted) return;
        if (s == 'notListening' || s == 'done') {
          setState(() => _isListening = false);
        }
      },
    );

    if (!mounted) return;
    setState(() => _speechAvailable = ok);
  }



  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    _autoStopTimer?.cancel();
    _speech.stop();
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

  Future<void> _toggleListening() async {
  if (!_speechAvailable) return;

  if (_isListening) {
    await _stopListening();
    return;
  }

  _focusNode.requestFocus();

  setState(() => _isListening = true);

  // ✅ hard stop after X seconds even if user says nothing
  _autoStopTimer?.cancel();
  _autoStopTimer = Timer(const Duration(seconds: 10), () {
    _stopListening();
  });

  await _speech.listen(
    localeId: 'el_GR',
    listenMode: stt.ListenMode.dictation,
    partialResults: true,

    // ✅ stop automatically if there is silence for this long
    pauseFor: const Duration(seconds: 3),

    // ✅ absolute max listening time (acts as another safety stop)
    listenFor: const Duration(seconds: 12),

    onResult: (result) {
      final text = result.recognizedWords;

      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );

      _filterKeywords(text);

      // Optional: reset the hard-stop timer whenever we keep getting speech
      _autoStopTimer?.cancel();
      _autoStopTimer = Timer(const Duration(seconds: 10), () {
        _stopListening();
      });

      if (result.finalResult) {
        _stopListening();
      }
    },
  );
}


  void _onKeywordSelected(Keyword keyword) {
  _stopListening();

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
    if (mounted) {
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
    final double finalHeight =
        calculatedHeight < maxListHeight ? calculatedHeight : maxListHeight;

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
              const SizedBox(height: 2),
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

                  // Mic button (tap to start/stop voice typing)
                  IconButton(
                    icon: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: color2,
                    ),
                    onPressed: _toggleListening,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              if (_isOptionsVisible)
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
