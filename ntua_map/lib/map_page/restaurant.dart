import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../globals/colors.dart';
import 'place_detail_sheets.dart';
import 'package:firebase_core/firebase_core.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';

class RestaurantSheet extends StatelessWidget {
  final String title;

  const RestaurantSheet({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return _RestaurantSheetContent(title: title);
  }
}

class _RestaurantSheetContent extends StatefulWidget {
  final String title;

  const _RestaurantSheetContent({required this.title});

  @override
  State<_RestaurantSheetContent> createState() =>
      _RestaurantSheetContentState();
}

class _RestaurantSheetContentState extends State<_RestaurantSheetContent> {
  final ValueNotifier<String?> _selectedFoodNotifier = ValueNotifier(null);
  final ScrollController _scrollController = ScrollController();

  // Firestore instance using the named app
  late final FirebaseFirestore _firestore;
  late final Stream<QuerySnapshot> _historyStream;

  final List<String> _foodOptions = const [
    'Pasta with red sauce',
    'Pita: spaghetti with minced meat',
    'Chicken with rice',
    'Greek salad with feta',
    'Yogurt with fruits',
    'Omelette with veggies',
    'Sandwich with turkey',
  ];

  @override
  void initState() {
    super.initState();
    // Get Firestore instance for the named app
    _firestore = FirebaseFirestore.instanceFor(app: Firebase.app());

    // Create stream that listens to food_history collection, ordered by timestamp
    _historyStream = _firestore
        .collection('food_history')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _selectedFoodNotifier.dispose();
    super.dispose();
  }

  @override
  void _showTopToast(String msg) {
    if (!mounted) return;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'toast',
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 150),
      pageBuilder: (_, __, ___) {
        return SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    msg,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (_, anim, __, child) {
        return FadeTransition(opacity: anim, child: child);
      },
    );

    // Auto close after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (Navigator.of(context, rootNavigator: true).canPop()) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const hours = OpeningHours({
      DateTime.monday: [
        TimeRange(
          TimeOfDay(hour: 9, minute: 0),
          TimeOfDay(hour: 10, minute: 30),
        ),
        TimeRange(
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 16, minute: 0),
        ),
        TimeRange(
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 21, minute: 0),
        ),
      ],
      DateTime.tuesday: [
        TimeRange(
          TimeOfDay(hour: 9, minute: 0),
          TimeOfDay(hour: 10, minute: 30),
        ),
        TimeRange(
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 16, minute: 0),
        ),
        TimeRange(
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 21, minute: 0),
        ),
      ],
      DateTime.wednesday: [
        TimeRange(
          TimeOfDay(hour: 9, minute: 0),
          TimeOfDay(hour: 10, minute: 30),
        ),
        TimeRange(
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 16, minute: 0),
        ),
        TimeRange(
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 21, minute: 0),
        ),
      ],
      DateTime.thursday: [
        TimeRange(
          TimeOfDay(hour: 9, minute: 0),
          TimeOfDay(hour: 10, minute: 30),
        ),
        TimeRange(
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 16, minute: 0),
        ),
        TimeRange(
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 21, minute: 0),
        ),
      ],
      DateTime.friday: [
        TimeRange(
          TimeOfDay(hour: 9, minute: 0),
          TimeOfDay(hour: 10, minute: 30),
        ),
        TimeRange(
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 16, minute: 0),
        ),
        TimeRange(
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 21, minute: 0),
        ),
      ],
      DateTime.saturday: [
        TimeRange(
          TimeOfDay(hour: 9, minute: 0),
          TimeOfDay(hour: 10, minute: 30),
        ),
        TimeRange(
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 16, minute: 0),
        ),
        TimeRange(
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 21, minute: 0),
        ),
      ],
      DateTime.sunday: [
        TimeRange(
          TimeOfDay(hour: 9, minute: 0),
          TimeOfDay(hour: 10, minute: 30),
        ),
        TimeRange(
          TimeOfDay(hour: 12, minute: 0),
          TimeOfDay(hour: 16, minute: 0),
        ),
        TimeRange(
          TimeOfDay(hour: 18, minute: 0),
          TimeOfDay(hour: 21, minute: 0),
        ),
      ],
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StatusRow(hours: hours),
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
            child: StreamBuilder<QuerySnapshot>(
              stream: _historyStream,
              builder: (context, streamSnapshot) {
                if (streamSnapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${streamSnapshot.error}',
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  );
                }

                if (streamSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                }

                final List<_FoodEntry> history = _processSnapshot(
                  streamSnapshot,
                );

                if (streamSnapshot.hasData && history.isNotEmpty) {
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

                if (history.isEmpty) {
                  return const Center(
                    child: Text(
                      'No food history yet',
                      style: TextStyle(color: color11, fontSize: 12),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final entry = history[index];
                    return _HistoryRow(time: entry.time, text: entry.text);
                  },
                );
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
                style: TextStyle(color: color11, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color3.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(canvasColor: color3),
                  child: ValueListenableBuilder<String?>(
                    valueListenable: _selectedFoodNotifier,
                    builder: (context, selectedFood, child) {
                      return DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedFood,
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
                            _selectedFoodNotifier.value = value;
                          },
                        ),
                      );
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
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
        const PhotoRow(
          images: [
            AssetImage('assets/Restaurant/image1.jpg'),
            AssetImage('assets/Restaurant/image2.jpg'),
            AssetImage('assets/Restaurant/image3.jpg'),
            AssetImage('assets/Restaurant/image4.jpg'),
            AssetImage('assets/Restaurant/image5.jpg'),
          ],
        ),
      ],
    );
  }

  List<_FoodEntry> _processSnapshot(AsyncSnapshot<QuerySnapshot> snapshot) {
    final List<_FoodEntry> history = [];
    if (snapshot.hasData) {
      for (var doc in snapshot.data!.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final time = data['time'] ?? '';
        final text = data['text'] ?? '';
        final timestamp = data['timestamp'] ?? '';
        if (timestamp != '') {
          if (timestamp.toDate().year == DateTime.now().year &&
              timestamp.toDate().month == DateTime.now().month &&
              timestamp.toDate().day == DateTime.now().day) {
            history.add(_FoodEntry(time: time, text: text));
          }
        }
      }
    }
    return history;
  }

  Future<void> _onSharePressed() async {
    final selectedFood = _selectedFoodNotifier.value;

    if (selectedFood == null) {
      return;
    }

    final now = TimeOfDay.now();
    final formattedTime = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(now);

    try {
      // Add document to Firestore with timestamp for ordering
      await _firestore.collection('food_history').add({
        'time': formattedTime,
        'text': selectedFood,
        'timestamp': FieldValue.serverTimestamp(),
      });
      // ✅ ADD XP +5 to current user (only after successful share)
      final user = AuthService().currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).set({
          'xp': FieldValue.increment(5),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        final notif = NotificationService();
        await notif.addXpNotification(delta: 5, reason: 'Restaurant share');

        // 3) In-app notification (SnackBar) ONLY if enabled
        final userSnap = await _firestore
            .collection('users')
            .doc(user.uid)
            .get();
        final inApp =
            (userSnap.data()?['inappnotifications'] as bool?) ?? false;

        if (inApp) {
          _showTopToast('Shared! +5 XP ✅');
        }
      }

      print("New food entry uploaded");

      // Reset the dropdown after successful upload
      _selectedFoodNotifier.value = null;
    } catch (e) {
      print("Error uploading food entry: $e");
      // Optional: Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving food: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
