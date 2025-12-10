import 'package:flutter/material.dart';
import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool _popup = false;
  bool _inApp = false;
  bool _update = false;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02; // ~2% ύψος
    final double smallGap = media.size.height * 0.015; // ~1.5% ύψος

    return Scaffold(
      backgroundColor: color13, // background = Pink

      body: Stack(
        children: [
          // ------- ΚΥΡΙΟ ΠΕΡΙΕΧΟΜΕΝΟ -------
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04), // 4% πλάτος
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // χώρος κάτω από το XP που είναι σε Positioned
                  SizedBox(height: verticalGap * 3),

                  // Τίτλος σελίδας με back και ΧΩΡΙΣ icon
                  const CenteredTitleBar(
                    title: 'Notifications',
                    showBack: true,
                  ),

                  SizedBox(height: verticalGap * 2),

                  // ----- Pop up notifications -----
                  _NotificationRow(
                    label: 'Pop up notifications',
                    value: _popup,
                    onChanged: (val) {
                      setState(() => _popup = val);
                      _showToggleMessage(context, 'Pop up notifications', val);
                    },
                  ),

                  SizedBox(height: smallGap),
                  const Divider(color: color8),

                  // ----- In app notifications -----
                  _NotificationRow(
                    label: 'In app notifications',
                    value: _inApp,
                    onChanged: (val) {
                      setState(() => _inApp = val);
                      _showToggleMessage(context, 'In app notifications', val);
                    },
                  ),

                  SizedBox(height: smallGap),
                  const Divider(color: color8),

                  // ----- Update notification -----
                  _NotificationRow(
                    label: 'Update notification',
                    value: _update,
                    onChanged: (val) {
                      setState(() => _update = val);
                      _showToggleMessage(context, 'Update notification', val);
                    },
                  ),

                  SizedBox(height: smallGap),
                  const Divider(color: color8),
                ],
              ),
            ),
          ),

          // ------- XP BUBBLE (ίδιες συντεταγμένες με Settings/Connect) -------
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),

      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }

  void _showToggleMessage(BuildContext context, String label, bool isOn) {
    final state = isOn ? 'on' : 'off';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label: $state', style: smallTextStyle(color: color11)),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: mediumTextStyle()),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: color7,
          activeTrackColor: color1,
          inactiveThumbColor: color2,
          inactiveTrackColor: color1,
        ),
      ],
    );
  }
}
