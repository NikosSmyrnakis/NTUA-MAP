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

// ✅ ΝΕΟ: verify email page
import 'services/verify_email_page.dart'; // ✅ Η σελίδα επιβεβαίωσης email

// ✅ ΝΕΟ: route guard (για να μη γίνεται bypass με url bar /map)
import 'services/auth_gate.dart';

// ✅ ADDED (from the "correct one"): bug report + route tracking + navigatorKey
import 'bug_report/bug_report_controller.dart';
import 'bug_report/route_tracker.dart';

import 'settings/notifications_inbox.dart';
import 'settings/notifications.dart';
import 'settings/profile.dart';
import 'settings/roadmap.dart';

import 'services/chest_notification_service.dart';
import 'services/update_notification_service.dart';

// ✅ ADDED: same globals as the "correct one"
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final RouteTracker routeTracker = RouteTracker();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ ADDED: initialize BugReportController exactly like the "correct one"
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
    // ignore: avoid_print
    print("My Auth Firebase initialized (Secondary)");
  } catch (e) {
    // ignore: avoid_print
    print("Error initializing Firebase: $e");
  }

  chestnotificationService.instance.init(navigatorKey: navigatorKey);
  UpdateNotificationService.instance.init(navigatorKey: navigatorKey); // ✅

  runApp(const NTUAmapApp());
}

class NTUAmapApp extends StatelessWidget {
  const NTUAmapApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ✅ Helper: ξεκίνα services μόνο όταν υπάρχει verified user
    void startServices(User user) {
      chestnotificationService.instance.startForUser(user);
      UpdateNotificationService.instance.startForUser(user); // ✅
    }

    // ✅ Helper: σταμάτα services όταν δεν υπάρχει user ή δεν είναι verified
    void stopServices() {
      chestnotificationService.instance.stop();
      UpdateNotificationService.instance.stop(); // ✅
    }

    // ✅ Helper: Guard wrapper για protected pages
    Widget guard(Widget child) {
      return AuthGate(
        child: child,
        requireVerified: true, // ✅ υποχρεωτικό email verification
        onAccessGranted: startServices,
        onAccessDenied: stopServices,
      );
    }

    return MaterialApp(
      // ✅ ADDED: same navigatorKey + observers as the "correct one"
      navigatorKey: navigatorKey,
      navigatorObservers: [routeTracker],

      title: 'NTUAmap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: color4, useMaterial3: true),

      // --- ΑΛΛΑΓΗ ΕΔΩ ---
      // ✅ Αντί για MapPage απευθείας, βάζουμε guard
      // ✅ Έτσι αν ο χρήστης ΔΕΝ είναι logged in ή ΔΕΝ είναι verified -> δεν μπαίνει
      home: guard(const MapPage()),

      routes: {
        // ✅ Public routes (χωρίς guard)
        '/login': (context) {
          stopServices();
          return const LoginPage();
        },
        '/verify-email': (context) {
          stopServices();
          return const VerifyEmailPage();
        },

        // ✅ Protected routes (guarded) -> NO BYPASS από url bar (π.χ. /map)
        '/map': (context) => guard(const MapPage()),
        '/settings': (context) => guard(const SettingsPage()),
        '/connect': (context) => guard(const ConnectPage()),
        '/chatbot': (context) => guard(const ChatScreen()),
        // ✅ Notifications
        '/notifications-settings': (context) => guard(const NotificationsPage()),
        '/notifications': (context) => guard(NotificationsInboxPage()),
        // ✅ Needed because NotificationService uses these
        '/profile': (context) => guard(const ProfilePage()),
        '/roadmap': (context) => guard(const RoadmapPage()),
      },
    );
  }
}

