import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // ✅ HardwareKeyboard / KeyEvent
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shake/shake.dart';

import '../services/auth_service.dart';
import 'report_bug_sheet.dart';
import 'route_tracker.dart';

class BugReportController {
  // Lazy getter to avoid accessing a non-initialized Firebase app.
  FirebaseFirestore get _db =>
      FirebaseFirestore.instanceFor(app: Firebase.app());

  String? get _uid => AuthService().currentUser?.uid;

  BugReportController._();
  static final BugReportController instance = BugReportController._();

  ShakeDetector? _detector;
  bool _sheetOpen = false;
  DateTime? _lastTrigger;

  late GlobalKey<NavigatorState> _navigatorKey;
  late RouteTracker _routeTracker;

  // ✅ Keyboard handler reference so we can remove it on dispose
  bool _keyboardHandlerAttached = false;

  void init({
    required GlobalKey<NavigatorState> navigatorKey,
    required RouteTracker routeTracker,
  }) {
    _navigatorKey = navigatorKey;
    _routeTracker = routeTracker;

    // Mobile shake only
    if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)) {
      _detector = ShakeDetector.autoStart(
        onPhoneShake: (_) => _onTrigger(),
        minimumShakeCount: 2,
        shakeSlopTimeMS: 500,
        shakeCountResetTime: 1200,
        shakeThresholdGravity: 2.7,
      );
    } else {
      // Web/Desktop shortcut: Ctrl+Shift+B
      _initKeyboardShortcut();
    }
  }

  /// Call this if you ever want to clean up (optional).
  void dispose() {
    _detector?.stopListening();
    _detector = null;

    if (_keyboardHandlerAttached) {
      HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
      _keyboardHandlerAttached = false;
    }
  }

  void _initKeyboardShortcut() {
    if (_keyboardHandlerAttached) return;
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
    _keyboardHandlerAttached = true;
  }

  bool _handleKeyEvent(KeyEvent event) {
    // Only act on key down.
    if (event is! KeyDownEvent) return false;

    final keys = HardwareKeyboard.instance.logicalKeysPressed;

    final ctrlPressed = keys.contains(LogicalKeyboardKey.controlLeft) ||
        keys.contains(LogicalKeyboardKey.controlRight);

    final shiftPressed = keys.contains(LogicalKeyboardKey.shiftLeft) ||
        keys.contains(LogicalKeyboardKey.shiftRight);

    final bPressed = event.logicalKey == LogicalKeyboardKey.keyB;

    if (ctrlPressed && shiftPressed && bPressed) {
      _onTrigger();
      return true; // handled
    }

    return false;
  }

  Future<void> _onTrigger() async {
    final now = DateTime.now();
    if (_lastTrigger != null &&
        now.difference(_lastTrigger!) < const Duration(seconds: 3)) {
      return;
    }
    _lastTrigger = now;

    if (_sheetOpen) return;

    final ctx = _navigatorKey.currentContext;
    if (ctx == null) return;

    _sheetOpen = true;

    try {
      await showModalBottomSheet(
        context: ctx,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ReportBugSheet(
          currentRouteListenable: _routeTracker.currentRoute,
          onSubmit: _submitToFirestore,
        ),
      );
    } finally {
      _sheetOpen = false;
    }
  }

  Future<void> _submitToFirestore({
    required String title,
    required String description,
    required String? steps,
    required String? route,
  }) async {
    try {
      final uid = _uid;
      final pkg = await PackageInfo.fromPlatform();
      final deviceInfo = DeviceInfoPlugin();

      String deviceSummary = "unknown";
      try {
        final info = await deviceInfo.deviceInfo;
        deviceSummary = info.data.toString();
      } catch (_) {}

      await _db.collection('bug_reports').add({
        'title': title.trim(),
        'description': description.trim(),
        'steps': (steps ?? '').trim(),
        'route': route,
        'uid': uid,
        'appName': pkg.appName,
        'packageName': pkg.packageName,
        'version': pkg.version,
        'buildNumber': pkg.buildNumber,
        'device': deviceSummary,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'new',
      });
    } catch (e) {
      debugPrint("Failed to submit bug report: $e");
    }
  }
}
