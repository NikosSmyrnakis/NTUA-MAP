import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart'; // Firebase Database import
import '../globals/colors.dart';
import 'place_detail_sheets.dart';
import 'package:firebase_core/firebase_core.dart'; // For Firebase initialization

class RestaurantSheet extends StatefulWidget {
  final String title;

  const RestaurantSheet({super.key, required this.title});

  @override
  State<RestaurantSheet> createState() => RestaurantSheetState();
}

class RestaurantSheetState extends State<RestaurantSheet> {
  final List<_FoodEntry> _history = [];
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
  void initState() {
    super.initState();
    _loadFoodHistory(); // Load the food history from Firebase when widget is initialized
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _ensureFirebaseInitialized(), // Ensure Firebase is initialized
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          ); // Show a loading spinner while waiting for Firebase
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error initializing Firebase: ${snapshot.error}'),
          );
        }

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

            // Food history display
            const Text(
              'Food History:',
              style: TextStyle(color: color11, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color3.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SizedBox(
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

            // Dropdown to select food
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color3.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        // 👇 αυτό ορίζει το background του ανοιχτού dropdown menu
                        canvasColor: color3,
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
                            'Select food',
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
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color2,
                    foregroundColor: color11,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed:
                      _onSharePressed, // Trigger method to upload the selected food
                  child: const Text('Share'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const PhotoRow(
            images: [
              AssetImage('assets/Restaurant/image1.jpg'),
              AssetImage('assets/Restaurant/image2.jpg'),
              AssetImage('assets/Restaurant/image3.jpg'),
              AssetImage('assets/Restaurant/image4.jpg'),
              AssetImage('assets/Restaurant/image5.jpg'),
            ],
            ), // If you have any additional widgets to display
          ],
        );
      },
    );
  }

  Future<void> _ensureFirebaseInitialized() async {
    // This ensures Firebase is initialized
    try {
      await Firebase.initializeApp();
      print("Firebase initialized successfully");
    } catch (e) {
      print("Error initializing Firebase: $e");
      throw Exception('Firebase initialization failed');
    }
  }

  // Load the food history from Firebase
  void _loadFoodHistory() {
    final database = FirebaseDatabase.instance.ref('food_history');
    database
        .once()
        .then((DatabaseEvent snapshot) {
          // Check if the snapshot exists
          if (snapshot.snapshot.exists) {
            final data = snapshot.snapshot.value as Map<dynamic, dynamic>;
            setState(() {
              _history.clear();
              data.forEach((key, value) {
                final foodEntry = value as Map<dynamic, dynamic>;
                final time = foodEntry['time'] ?? '';
                final text = foodEntry['text'] ?? '';
                _history.add(
                  _FoodEntry(time: time, text: text),
                ); // Add data to the list
              });
            });
          } else {
            print("No food history found.");
          }
        })
        .catchError((e) {
          print(
            "Error loading food history: $e",
          ); // Error handling if the fetch fails
        });
  }

  // Upload the new meal to Firebase
  void _onSharePressed() async {
    if (_selectedFood == null) {
      return; // Don't upload if no food item is selected
    }

    final now = TimeOfDay.now();
    final formattedTime = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(now);

    setState(() {
      _history.add(
        _FoodEntry(time: formattedTime, text: _selectedFood!),
      ); // Add the selected food to history list
    });

    // Save the new food entry to Firebase
    final database = FirebaseDatabase.instance.ref('food_history');
    try {
      await database.push().set({'time': formattedTime, 'text': _selectedFood});
      print("New food entry uploaded successfully");

      // Scroll to the bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      print("Error uploading food entry: $e");
    }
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
              style: const TextStyle(color: color11, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
