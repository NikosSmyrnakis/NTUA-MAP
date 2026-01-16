import 'package:flutter/material.dart';

import '../globals/colors.dart';
// import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart';
import '../globals/fonts.dart';

import '../services/profile_service.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final ProfileService _profileService = ProfileService();

  // bool _popup = false;
  bool _inApp = false;
  bool _update = false;

  // initial values από Firestore (για να αποφεύγουμε άσκοπα writes)
  // bool? _initialPopup;
  bool? _initialInApp;
  bool? _initialUpdate;

  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _loading = true);

    try {
      final data = await _profileService.getMyProfile();
      if (!mounted) return;

      // existing values (default false if missing)
      // final bool popup = (data?['popupnotifications'] as bool?) ?? false;
      final bool inApp = (data?['inappnotifications'] as bool?) ?? false;
      final bool update = (data?['updatenotifications'] as bool?) ?? false;

      setState(() {
        // _popup = popup;
        _inApp = inApp;
        _update = update;

        // _initialPopup = popup;
        _initialInApp = inApp;
        _initialUpdate = update;

        _loading = false;
      });

      // (προαιρετικό) σπρώχνει defaults αν λείπουν πεδία
      if (data == null ||
          // !data.containsKey('popupnotifications') ||
          !data.containsKey('inappnotifications') ||
          !data.containsKey('updatenotifications')) {
        await _profileService.updateMyProfile({
          // 'popupnotifications': popup,
          'inappnotifications': inApp,
          'updatenotifications': update,
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      _snack("Σφάλμα φόρτωσης: $e");
    }
  }

  Future<void> _saveToggle({
    required String field,
    required bool value,
    required String label,
  }) async {
    // Avoid no-op writes
    // if (field == 'popupnotifications' &&
    //     _initialPopup != null &&
    //     value == _initialPopup) {
    //   return;
    // }

    if (field == 'inappnotifications' &&
        _initialInApp != null &&
        value == _initialInApp) {
      return;
    }

    if (field == 'updatenotifications' &&
        _initialUpdate != null &&
        value == _initialUpdate) {
      return;
    }

    // rollback values if save fails
    // final oldPopup = _popup;
    final oldInApp = _inApp;
    final oldUpdate = _update;

    setState(() => _saving = true);

    try {
      await _profileService.updateMyProfile({field: value});
      if (!mounted) return;

      setState(() {
        // if (field == 'popupnotifications') _initialPopup = value;
        if (field == 'inappnotifications') _initialInApp = value;
        if (field == 'updatenotifications') _initialUpdate = value;
      });

      _showToggleMessage(context, label, value);
    } catch (e) {
      if (!mounted) return;

      // rollback UI
      setState(() {
        // _popup = oldPopup;
        _inApp = oldInApp;
        _update = oldUpdate;
      });

      _snack("Σφάλμα αποθήκευσης: $e");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: smallTextStyle(color: color11)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showToggleMessage(BuildContext context, String label, bool isOn) {
    final state = isOn ? 'on' : 'off';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label: $state', style: smallTextStyle(color: color11)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;
    final double smallGap = media.size.height * 0.015;

    return Scaffold(
      backgroundColor: color13,
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: verticalGap * 3),
                  const CenteredTitleBar(
                    title: 'Notifications',
                    showBack: true,
                  ),
                  SizedBox(height: verticalGap * 2),

                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(12.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else ...[
                    // _NotificationRow(
                    //   label: 'Pop up notifications',
                    //   value: _popup,
                    //   enabled: !_saving,
                    //   onChanged: (val) {
                    //     setState(() => _popup = val);
                    //     _saveToggle(
                    //       field: 'popupnotifications',
                    //       value: val,
                    //       label: 'Pop up notifications',
                    //     );
                    //   },
                    // ),
                    // SizedBox(height: smallGap),
                    // const Divider(color: color8),
                    _NotificationRow(
                      label: 'In app notifications',
                      value: _inApp,
                      enabled: !_saving,
                      onChanged: (val) {
                        setState(() => _inApp = val);
                        _saveToggle(
                          field: 'inappnotifications',
                          value: val,
                          label: 'In app notifications',
                        );
                      },
                    ),
                    SizedBox(height: smallGap),
                    const Divider(color: color8),

                    _NotificationRow(
                      label: 'Update notification',
                      value: _update,
                      enabled: !_saving,
                      onChanged: (val) {
                        setState(() => _update = val);
                        _saveToggle(
                          field: 'updatenotifications',
                          value: val,
                          label: 'Update notification',
                        );
                      },
                    ),
                    SizedBox(height: smallGap),
                    const Divider(color: color8),
                  ],
                ],
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),
      // bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  final String label;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _NotificationRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: mediumTextStyle()),
        Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
          activeThumbColor: color7,
          activeTrackColor: color1,
          inactiveThumbColor: color2,
          inactiveTrackColor: color1,
        ),
      ],
    );
  }
}
