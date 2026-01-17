import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Import Firebase Core

// Import Firebase Database
import 'map_page/map_page.dart'; // Import the MapPage file
import 'globals/colors.dart'; // Import the colors file
import 'settings/settings_page.dart'; // Import the SettingsPage file
import 'connect/connect.dart'; // Import the ConnectPage file
import 'chat_screen.dart'; // Import Chibby

// --- ΝΕΑ IMPORTS ΓΙΑ ΤΟ LOGIN ---
import 'login_signup_resetP.dart'; // Η σελίδα εισόδου

// ✅ ΝΕΟ: verify email page
import 'services/verify_email_page.dart'; // ✅ Η σελίδα επιβεβαίωσης email

// ✅ ADDED (from the "correct one"): bug report + route tracking + navigatorKey
import 'bug_report/bug_report_controller.dart';
import 'bug_report/route_tracker.dart';

import 'settings/notifications_inbox.dart';
import 'settings/notifications.dart';
import 'settings/profile.dart';
import 'settings/roadmap.dart';

import 'services/chest_notification_service.dart';
import 'services/update_notification_service.dart';
import 'services/ece_event_service.dart'; // ✅ ADD at top

import 'globals/route_observer.dart';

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
    await EceEventsService.syncOncePerDayIfNeeded(); // ✅ ADD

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
    return MaterialApp(
      // ✅ ADDED: same navigatorKey + observers as the "correct one"
      navigatorKey: navigatorKey,
      navigatorObservers: [routeTracker, routeObserver],

      title: 'NTUAmap',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(scaffoldBackgroundColor: color4, useMaterial3: true),

      // ✅ Home χωρίς route-guard (επιτρέπεται άμεσο άνοιγμα και via URL)
      home: const MapPage(),

      routes: {
        // Routes χωρίς guard (επιτρέπεται άμεσο άνοιγμα και via URL)
        '/login': (context) => const LoginPage(),
        '/verify-email': (context) => const VerifyEmailPage(),

        '/map': (context) => const MapPage(),
        '/settings': (context) => const SettingsPage(),
        '/connect': (context) => const ConnectPage(),
        '/chatbot': (context) => const ChatScreen(),
        // ✅ Notifications
        '/notifications-settings': (context) => const NotificationsPage(),
        '/notifications': (context) => NotificationsInboxPage(),
        // ✅ Needed because NotificationService uses these
        '/profile': (context) => const ProfilePage(),
        '/roadmap': (context) => const RoadmapPage(),
      },
    );
  }
}
