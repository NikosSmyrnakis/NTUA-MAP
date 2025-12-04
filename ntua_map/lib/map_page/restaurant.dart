// ---------------------- RESTAURANT ----------------------
import 'package:flutter/material.dart';
import '../globals/colors.dart';
import 'place_detail_sheets.dart';

class RestaurantSheet extends StatefulWidget {
  final String title;

  const RestaurantSheet({required this.title});

  @override
  State<RestaurantSheet> createState() => RestaurantSheetState();
}

class RestaurantSheetState extends State<RestaurantSheet> {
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
        const StatusRow(isOpen: true),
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
        const PhotoRow(),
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
