import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Import Firebase Core
import 'package:firebase_auth/firebase_auth.dart'; // <--- ΝΕΟ: Χρειάζεται για τον έλεγχο χρήστη

// Import Firebase Database
import 'map_page/map_page.dart'; // Import the MapPage file
import 'globals/colors.dart'; // Import the colors file
import 'settings/settings_page.dart'; // Import the SettingsPage file
import 'connect/connect.dart'; // Import the ConnectPage file
import 'chat_screen.dart'; // Import Chibby

// --- ΝΕΑ IMPORTS ΓΙΑ ΤΟ LOGIN ---
import 'login_signup_resetP.dart'; // Η σελίδα εισόδου
import 'services/auth_service.dart'; // Η λογική της σύνδεσης

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // 1. ΤΟΥ ΝΙΚΟΥ (Default - Χάρτες & Βάση)
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyBdw17lpMEt8m_Fv-TVfSjKMsnjIHbo85g',
        appId: '1:329364284214:web:fb1d3cfae1d3c93cd34997',
        messagingSenderId: '329364284214',
        projectId: 'ntuamap',
        databaseURL: 'https://ntuamap-default-rtdb.firebaseio.com',
      ),
    );
    print("Nick's Firebase initialized (Default)");

    // 2. ΤΟ ΔΙΚΟ ΣΟΥ (Secondary - Μόνο για Login)
    await Firebase.initializeApp(
      name: 'authApp', // <--- Δίνουμε ΟΝΟΜΑ για να το ξεχωρίζουμε
      options: const FirebaseOptions(
        apiKey: 'AIzaSyAxb-PhXyX490W3opz8VLIvPFvjpxikFtY',
        appId: '1:192260770928:android:b78072cb0272e5b72538b5',
        messagingSenderId: '192260770928',
        projectId: 'ntuamap-df4c3',
        // databaseURL: δεν χρειάζεται αν θες μόνο auth
      ),
    );
    print("My Auth Firebase initialized (Secondary)");

  } catch (e) {
    print("Error initializing Firebase: $e");
  }

  runApp(const NTUAmapApp());
}


class NTUAmapApp extends StatelessWidget {
  const NTUAmapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NTUAmap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: color4, useMaterial3: true),
      
      // --- ΑΛΛΑΓΗ ΕΔΩ ---
      // Αντί για 'initialRoute: /map', χρησιμοποιούμε το home για να ελέγξουμε αν υπάρχει χρήστης.
      home: StreamBuilder<User?>(
        stream: AuthService().authStateChanges, // Ακούει αν ο χρήστης μπήκε ή βγήκε
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return const MapPage(); // Αν είναι συνδεδεμένος -> Χάρτης
          }
          return const LoginPage(); // Αν όχι -> Login
        },
      ),

      routes: {
        '/login': (context) => const LoginPage(), // <--- Πρόσθεσα αυτό
        '/map': (context) => const MapPage(),
        '/settings': (context) => const SettingsPage(),
        '/connect': (context) => const ConnectPage(),
        '/chatbot': (context) => const ChatScreen(),
      },
    );
  }
}
