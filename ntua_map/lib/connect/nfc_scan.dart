// NFC SHEET version (more like LibrarySheet) — NOT full screen
// works with TagPigeon in nfc_manager ^4.1.1
// - reads UID via dynamic fields (nfca/isodep/identifier/uid/id) + Map fallback
// - 15s timeout

import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:nfc_manager/nfc_manager.dart';

import '../globals/colors.dart';
import '../globals/fonts.dart';

import '../services/auth_service.dart';
import '../services/notification_service.dart';

class NfcScanSheet extends StatefulWidget {
  const NfcScanSheet({super.key});

  @override
  State<NfcScanSheet> createState() => _NfcScanSheetState();
}

class _NfcScanSheetState extends State<NfcScanSheet> {
  bool _busy = false;
  String _status = 'Ready to scan...';

  // ✅ (Change #2) Separate last scan info
  String? _lastScan;

  int _scanToken = 0;
  Timer? _timeoutTimer;

  // UID -> message
  final Map<String, String> uidMessages = {
    '04:83:82:62:B7:6D:80': 'Success! Last scan: amph1 tag!',
    '04:5D:D5:CA:BD:18:90': 'Success! Last scan: event1 tag!',
  };

  String _normalizeUid(String uid) => uid.replaceAll(':', '').toUpperCase();

  // debug OFF
  void _setDebug(String msg) {
    // debugPrint(msg);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startNfcSession();
    });
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    NfcManager.instance.stopSession();
    super.dispose();
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: smallTextStyle(color: color11)),
      ),
    );
  }

  // toast (ίδιο όπως το έχεις)
  void showTopToast(BuildContext context, String msg) {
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
                      color: color11,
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

    Future.delayed(const Duration(seconds: 2), () {
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) nav.pop();
    });
  }

  Future<void> _startNfcSession() async {
    if (!mounted) return;

    _setDebug('--- START SCAN ---');

    final isAvailable = await NfcManager.instance.isAvailable();
    _setDebug('NFC available: $isAvailable');

    if (!isAvailable) {
      if (!mounted) return;
      setState(() => _status = 'NFC is not available on this device');
      return;
    }

    final int myToken = ++_scanToken;

    try {
      await NfcManager.instance.stopSession();
      _setDebug('stopSession() ok');
    } catch (e) {
      _setDebug('stopSession() error: $e');
    }

    _timeoutTimer?.cancel();

    if (!mounted) return;
    setState(() {
      _status = 'Hold your card near the phone...';
      _busy = true;
      // optional: keep _lastScan as-is so user still sees previous result
    });

    _timeoutTimer = Timer(const Duration(seconds: 15), () async {
      if (!mounted) return;
      if (_scanToken != myToken) return;
      if (!_busy) return;

      _setDebug('TIMEOUT fired (15s)');

      setState(() {
        _busy = false;
        _status = 'Timeout (15s). No tag detected.';
      });

      try {
        await NfcManager.instance.stopSession();
      } catch (_) {}
    });

    try {
      await NfcManager.instance.startSession(
        pollingOptions: {
          NfcPollingOption.iso14443,
          NfcPollingOption.iso15693,
          NfcPollingOption.iso18092,
        },
        onDiscovered: (NfcTag tag) async {
          _setDebug('onDiscovered FIRED ✅');

          if (_scanToken == myToken) _scanToken++;
          _timeoutTimer?.cancel();

          try {
            final uid = _extractUidHex(tag, log: _setDebug);
            _setDebug('extractUidHex() = $uid');

            if (uid == null || uid.isEmpty) {
              if (!mounted) return;
              setState(() {
                _status = 'Could not read UID from this card';
                _busy = false;
              });
              await NfcManager.instance.stopSession(
                errorMessageIos: 'UID read failed',
              );
              return;
            }

            final uidNorm = _normalizeUid(uid);

            final Map<String, String> normMap = {
              for (final e in uidMessages.entries)
                _normalizeUid(e.key): e.value,
            };

            final msg = normMap[uidNorm];

            if (!mounted) return;

            if (msg == null) {
              setState(() {
                _status = 'Unknown tag (no points)';
                _busy = false;
                _lastScan = null; // ✅ (Change #2) clear last scan on unknown
              });
              await NfcManager.instance.stopSession();
              return;
            }

            // ✅ (Change #2) Save last scan nicely
            final cleaned = msg
                .replaceFirst('Success! Last scan:', 'Last scan:')
                .trim();

            setState(() {
              _status = 'Success!';
              _lastScan = cleaned;
            });

            await _awardXp(context, delta: 5, reason: 'NFC scan');

            if (!mounted) return;
            setState(() {
              _busy = false;
            });

            await NfcManager.instance.stopSession();
          } catch (e) {
            if (!mounted) return;
            setState(() {
              _status = 'NFC Error: $e';
              _busy = false;
            });
            await NfcManager.instance.stopSession(
              errorMessageIos: e.toString(),
            );
          }
        },
      );

      if (!mounted) return;
      setState(() {
        _status = 'Scanning... (bring card close)';
      });
    } catch (e) {
      _timeoutTimer?.cancel();
      if (!mounted) return;
      setState(() {
        _busy = false;
        _status = 'Failed to start NFC session: $e';
      });
    }
  }

  Future<void> _awardXp(
    BuildContext context, {
    required int delta,
    required String reason,
  }) async {
    final user = AuthService().currentUser;
    if (user == null) {
      _showMessage(context, 'No user logged in');
      return;
    }

    try {
      final db = FirebaseFirestore.instanceFor(app: Firebase.app());
      await db.collection('users').doc(user.uid).set({
        'xp': FieldValue.increment(delta),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      _showMessage(context, 'XP write Error: $e');
      return;
    }

    try {
      final notif = NotificationService();
      await notif.addXpNotification(delta: delta, reason: reason);
    } catch (_) {}

    try {
      final doc = await FirebaseFirestore.instanceFor(
        app: Firebase.app(),
      ).collection('users').doc(user.uid).get();

      final inApp = (doc.data()?['inappnotifications'] as bool?) ?? false;
      if (inApp) showTopToast(context, 'Shared! +$delta XP ✅');
    } catch (_) {}
  }

  String? _extractUidHex(NfcTag tag, {void Function(String)? log}) {
    final raw = tag.data;

    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);

      final nfca = map['nfca'];
      if (nfca is Map && nfca['identifier'] is List) {
        return _bytesToHex(_toIntList(nfca['identifier'])!);
      }

      final isodep = map['isodep'];
      if (isodep is Map && isodep['identifier'] is List) {
        return _bytesToHex(_toIntList(isodep['identifier'])!);
      }
    }

    dynamic d = raw;

    List<int>? tryGetBytes(String label, dynamic Function() getter) {
      try {
        final v = getter();
        final bytes = _toIntList(v);
        if (log != null) log('$label: ${v == null ? "null" : v.runtimeType}');
        return bytes;
      } catch (e) {
        if (log != null) log('$label failed: $e');
        return null;
      }
    }

    final b1 = tryGetBytes('raw.nfca.identifier', () => (d.nfca).identifier);
    if (b1 != null && b1.isNotEmpty) return _bytesToHex(b1);

    final b2 = tryGetBytes(
      'raw.isodep.identifier',
      () => (d.isodep).identifier,
    );
    if (b2 != null && b2.isNotEmpty) return _bytesToHex(b2);

    final b3 = tryGetBytes(
      'raw.isoDep.identifier',
      () => (d.isoDep).identifier,
    );
    if (b3 != null && b3.isNotEmpty) return _bytesToHex(b3);

    final b4 = tryGetBytes('raw.nfcA.identifier', () => (d.nfcA).identifier);
    if (b4 != null && b4.isNotEmpty) return _bytesToHex(b4);

    final b5 = tryGetBytes('raw.identifier', () => d.identifier);
    if (b5 != null && b5.isNotEmpty) return _bytesToHex(b5);

    final b6 = tryGetBytes('raw.uid', () => d.uid);
    if (b6 != null && b6.isNotEmpty) return _bytesToHex(b6);

    final b7 = tryGetBytes('raw.id', () => d.id);
    if (b7 != null && b7.isNotEmpty) return _bytesToHex(b7);

    return null;
  }

  List<int>? _toIntList(dynamic v) {
    if (v == null) return null;
    if (v is Uint8List) return v.toList();
    if (v is List<int>) return v;
    if (v is List) {
      try {
        return v.map((e) => e as int).toList();
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  String _bytesToHex(List<int> bytes) {
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join()
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    final double sheetMaxHeight = media.size.height * 0.52;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: sheetMaxHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: media.size.width * 0.05,
          vertical: 10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            const SizedBox(height: 6),
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: color11.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Title row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(width: 40),
                const Expanded(
                  child: Text(
                    'Scan NFC',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color11,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: color11, size: 20),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 6),

            const Text(
              'Scan one of the supported tags to earn XP.',
              style: TextStyle(color: color11, fontSize: 12),
            ),

            // ✅ Supported tags box (match Food History style)
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color3.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Supported tags:',
                    style: TextStyle(
                      color: color11,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [_TagChip('amph1'), _TagChip('event1')],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Status + Button in same row
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    _status,
                    style: const TextStyle(
                      color: color11,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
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
                  onPressed: _busy ? null : _startNfcSession,
                  child: Text(_busy ? 'Scanning...' : 'Start Scan'),
                ),
              ],
            ),

            // ✅ (Change #4) Progress when scanning
            if (_busy) ...[
              const SizedBox(height: 10),
              const LinearProgressIndicator(minHeight: 3),
            ],

            // ✅ (Change #2) Last scan card (only when exists)
            if (_lastScan != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color5,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: color11, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _lastScan!,
                        style: const TextStyle(
                          color: color11,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // ✅ (Change #3) Help/info row
            Row(
              children: const [
                Icon(Icons.info_outline, color: color11, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Tip: Keep the card steady near the NFC area.',
                    style: TextStyle(color: color11, fontSize: 12),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}

// ✅ used by “Supported tags”
class _TagChip extends StatelessWidget {
  final String text;
  const _TagChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color5,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: color11,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
