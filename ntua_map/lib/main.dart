import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Import Firebase Core
import 'package:firebase_database/firebase_database.dart'; // Import Firebase Database
import 'map_page/map_page.dart'; // Import the MapPage file
import 'globals/colors.dart'; // Import the colors file
import 'settings_page.dart'; // Import the SettingsPage file
import 'map_page/test_marina.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure proper initialization of Flutter

  // Initialize Firebase with the default app (no custom name)
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyBdw17lpMEt8m_Fv-TVfSjKMsnjIHbo85g',
        appId: '1:329364284214:web:fb1d3cfae1d3c93cd34997',
        messagingSenderId: '329364284214',
        projectId: 'ntuamap',
        databaseURL: 'https://ntuamap-default-rtdb.firebaseio.com',
      ),
    );
    print("Firebase initialized successfully");
  } catch (e) {
    print("Error initializing Firebase: $e");
  }

  runApp(MapApp()); // Run the app after Firebase is initialized
}

class MapApp extends StatelessWidget {
  const MapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NTUAmap',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: color3, // Using color3 (Blue-Grey)
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const SettingsPage(), // Use MapPage as the home widget
    );
  }
}
