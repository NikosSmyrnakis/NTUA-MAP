import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../globals/colors.dart';
import '../../globals/XP.dart';
import '../../globals/titles.dart'; // CenteredTitleBar
import '../../globals/fonts.dart'; // text styles
import '../../services/ece_event_service.dart';

// σωστό path όπως στο pubspec.yaml (χωρίς ../)
const String calendarAsset = 'assets/connect/calendar.png';

const Color _textColor = Colors.black; // <-- όλα τα κείμενα μαύρα

String _formatDateShort(DateTime? dt) {
  if (dt == null) return '';
  final d = dt.toLocal();
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  final yyyy = d.year.toString();
  final hh = d.hour.toString().padLeft(2, '0');
  final min = d.minute.toString().padLeft(2, '0');
  return '$dd/$mm/$yyyy • $hh:$min';
}

class EventsPage extends StatefulWidget {
  const EventsPage({super.key});

  @override
  State<EventsPage> createState() => _EventsPageState();
}

class _EventsPageState extends State<EventsPage> {
  late Future<List<EceEvent>> _futureEvents;

  @override
  void initState() {
    super.initState();
    _futureEvents = EceEventsService.fetchEvents(flag: false, limit: 25);
  }

  void _retry() {
    setState(() {
      _futureEvents = EceEventsService.fetchEvents(flag: false, limit: 25);
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;

    return Scaffold(
      backgroundColor: color3,
      body: Stack(
        children: [
          // ΚΥΡΙΟ ΠΕΡΙΕΧΟΜΕΝΟ
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(media.size.width * 0.04),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: verticalGap * 3),
                  const CenteredTitleBar(title: 'Events', showBack: true),
                  SizedBox(height: verticalGap * 1.2),

                  // Μικρό calendar image στο κέντρο
                  Center(
                    child: Image.asset(
                      calendarAsset,
                      width: media.size.width * 0.10,
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: verticalGap * 1.2),

                  // Κάρτα με events (scrollable) - κρατάμε το ίδιο structure με πριν
                  Expanded(
                    child: Center(
                      child: SizedBox(
                        width: media.size.width * 0.7,
                        child: FutureBuilder<List<EceEvent>>(
                          future: _futureEvents,
                          builder: (context, snapshot) {
                            // Loading: δείχνουμε το υπάρχον skeleton
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const SingleChildScrollView(
                                child: EventsCardSkeleton(),
                              );
                            }

                            // Error: κάρτα error (μέσα στο ίδιο layout)
                            if (snapshot.hasError) {
                              return SingleChildScrollView(
                                child: EventsErrorCard(
                                  message:
                                      'Δεν μπόρεσα να φορτώσω τα events.\n${snapshot.error}',
                                  onRetry: _retry,
                                ),
                              );
                            }

                            final events = snapshot.data ?? const <EceEvent>[];

                            // Empty: κάρτα empty
                            if (events.isEmpty) {
                              return const SingleChildScrollView(
                                child: EventsEmptyCard(),
                              );
                            }

                            // Success: κάρτα με πραγματικά events (still scrollable)
                            return SingleChildScrollView(
                              child: EventsCard(events: events),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // XP bubble
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 0,
            right: 0,
            child: const HeaderRow(),
          ),
        ],
      ),
      // εδώ όντως δεν έχει bottomNavigationBar
    );
  }
}

/* =======================
   REAL EVENTS CARD
======================= */

class EventsCard extends StatelessWidget {
  final List<EceEvent> events;
  const EventsCard({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalPad = media.size.height * 0.015;

    return Container(
      decoration: BoxDecoration(
        color: color12, // ίδια ροζ κάρτα
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: media.size.width * 0.05,
        vertical: verticalPad,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < events.length; i++) ...[
            EventRow(event: events[i]),
            if (i != events.length - 1)
              const Divider(color: color8, thickness: 1),
          ],
        ],
      ),
    );
  }
}

class EventRow extends StatelessWidget {
  final EceEvent event;
  const EventRow({super.key, required this.event});

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

    // Για compatibility: σε κάποιες εκδόσεις Flutter δεν υπάρχει context.mounted.
    final element = context is Element ? context : null;
    if (element != null && !element.mounted) return;

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Δεν μπόρεσα να ανοίξω το link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double rowMinHeight = media.size.height * 0.055;

    final dateStr = _formatDateShort(event.displayedDate);

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => _openUrl(context, event.detailsUrl),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: rowMinHeight),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(event.title, style: smallTextStyle(color: _textColor)),
                    if (dateStr.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(dateStr, style: smallTextStyle(color: _textColor)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(
                Icons.open_in_new_rounded,
                color: _textColor,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* =======================
   ERROR / EMPTY CARDS
======================= */

class EventsErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const EventsErrorCard({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalPad = media.size.height * 0.015;

    return Container(
      decoration: BoxDecoration(
        color: color12,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: media.size.width * 0.05,
        vertical: verticalPad,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message,
            style: smallTextStyle(color: _textColor),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(foregroundColor: _textColor),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

class EventsEmptyCard extends StatelessWidget {
  const EventsEmptyCard({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalPad = media.size.height * 0.015;

    return Container(
      decoration: BoxDecoration(
        color: color12,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: media.size.width * 0.05,
        vertical: verticalPad,
      ),
      child: Center(
        child: Text(
          'Δεν υπάρχουν διαθέσιμα events.',
          style: smallTextStyle(color: _textColor),
        ),
      ),
    );
  }
}

/* =======================
   YOUR EXISTING SKELETON
======================= */

class EventsCardSkeleton extends StatelessWidget {
  const EventsCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalPad = media.size.height * 0.015;

    return Container(
      decoration: BoxDecoration(
        color: color12, // ροζ κάρτα
        borderRadius: BorderRadius.circular(24),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: media.size.width * 0.05,
        vertical: verticalPad,
      ),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
          EventRowSkeleton(),
        ],
      ),
    );
  }
}

class EventRowSkeleton extends StatelessWidget {
  const EventRowSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double rowHeight = media.size.height * 0.045;

    return Column(
      children: [
        SizedBox(
          height: rowHeight,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('', style: smallTextStyle(color: _textColor)),
          ),
        ),
        const Divider(color: color8, thickness: 1),
      ],
    );
  }
}
  