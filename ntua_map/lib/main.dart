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

  runApp(const NTUAmapApp()); // Run the app after Firebase is initialized
}


class NTUAmapApp extends StatelessWidget {
  const NTUAmapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NTUAmap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: color4,
        useMaterial3: true,
      ),
      initialRoute: '/map',
      routes: {
        '/map': (context) => const MapPage(),
        '/settings': (context) => const SettingsPage(),
        // μπορείς αργότερα να προσθέσεις:
        // '/connect': (context) => const ConnectPage(),
        // '/chatbot': (context) => const ChatBotPage(),
      },
    );
  }
}
