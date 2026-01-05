import 'package:flutter/foundation.dart'; // Import for ValueListenable
import 'package:flutter/material.dart';    // Import for Material components


class ReportBugSheet extends StatefulWidget {
  final ValueListenable<String?> currentRouteListenable;

  final Future<void> Function({
    required String title,
    required String description,
    required String? steps,
    required String? route,
  }) onSubmit;

  const ReportBugSheet({
    super.key,
    required this.currentRouteListenable,
    required this.onSubmit,
  });

  @override
  State<ReportBugSheet> createState() => _ReportBugSheetState();
}

class _ReportBugSheetState extends State<ReportBugSheet> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _steps = TextEditingController();

  bool _sending = false;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _steps.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    final t = _title.text.trim();
    final d = _desc.text.trim();

    if (t.isEmpty || d.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill Title and Description.")),
      );
      return;
    }

    setState(() => _sending = true);

    try {
      final route = widget.currentRouteListenable.value;
      await widget.onSubmit(
        title: t,
        description: d,
        steps: _steps.text,
        route: route,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Bug report sent. Thanks!")),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to send report: $e")),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final padBottom = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(12),
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + padBottom),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: ValueListenableBuilder<String?>(
          valueListenable: widget.currentRouteListenable,
          builder: (_, route, __) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Report a bug",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      onPressed: _sending ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                if (route != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Page: $route",
                      style: const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ),
                const SizedBox(height: 12),
                TextField(
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: "Title",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _desc,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: "What happened?",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _steps,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: "Steps to reproduce (optional)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    label: Text(_sending ? "Sending..." : "Send report"),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
