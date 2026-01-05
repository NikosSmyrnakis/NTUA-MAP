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
import 'bug_report/bug_report_controller.dart';
import 'bug_report/route_tracker.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final RouteTracker routeTracker = RouteTracker();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  BugReportController.instance.init(
    navigatorKey: navigatorKey,
    routeTracker: routeTracker,
  );

  try {
    // 2. ΤΟ ΔΙΚΟ ΣΟΥ (Secondary - Μόνο για Login)
    await Firebase.initializeApp(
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
      navigatorKey: navigatorKey,
      navigatorObservers: [routeTracker],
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
