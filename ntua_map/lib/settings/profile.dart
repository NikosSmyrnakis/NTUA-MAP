import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ntua_map/settings/history_page.dart';

import '../globals/colors.dart';
import '../globals/NavBar.dart';
import '../globals/XP.dart';
import '../globals/titles.dart'; // CenteredTitleBar
import '../globals/fonts.dart'; // text styles
import '../services/auth_service.dart';
import '../services/profile_service.dart';

import 'profile_settings.dart';
import 'roadmap.dart';
import 'history_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Name Surname',
  );
  final FocusNode _nameFocusNode = FocusNode();

  final ProfileService _profileService = ProfileService();

  int? _currentSemester;
  String? _userEmail;

  DateTime? _dob;
  String? _gender;

  bool _loadingProfile = true;

  // ✅ initial values από Firestore (για να ξέρουμε αν άλλαξε κάτι)
  String? _initialName;
  DateTime? _initialDob;
  String? _initialGender;

  // ✅ debounce για auto-save name
  Timer? _nameDebounce;

  @override
  void initState() {
    super.initState();
    _loadUserSemester().then((_) => _loadProfile());

    // ✅ autosave όταν αλλάζει το Name
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameDebounce?.cancel();
    _nameFocusNode.dispose();
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: smallTextStyle(color: color11)),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  // =========================
  // ✅ SEMESTER LOGIC
  // =========================

  Future<void> _loadUserSemester() async {
    final user = AuthService().currentUser;
    final email = user?.email;

    if (email == null) {
      setState(() {
        _userEmail = null;
        _currentSemester = null;
      });
      return;
    }

    final admissionYear = _extractAdmissionYear(email);
    if (admissionYear == null) {
      setState(() {
        _userEmail = email;
        _currentSemester = null;
      });
      return;
    }

    final sem = _calculateSemester(admissionYear, DateTime.now());
    setState(() {
      _userEmail = email;
      _currentSemester = sem;
    });
  }

  int? _extractAdmissionYear(String email) {
    final local = email.split('@').first;
    final match = RegExp(r'(\d{2})').firstMatch(local);
    if (match == null) return null;

    final yy = int.tryParse(match.group(1)!);
    if (yy == null) return null;

    return 2000 + yy;
  }

  int _calculateSemester(int admissionYear, DateTime now) {
    DateTime periodStart = DateTime(admissionYear, 9, 28);
    int sem = 1;

    if (now.isBefore(periodStart)) return 1;

    while (sem <= 10) {
      DateTime periodEnd;

      if (sem.isOdd) {
        periodEnd = DateTime(periodStart.year + 1, 2, 15);
      } else {
        periodEnd = DateTime(periodStart.year, 9, 27);
      }

      final endInclusive = periodEnd.add(const Duration(days: 1));
      if (now.isBefore(endInclusive)) return sem;

      periodStart = endInclusive;
      sem++;
    }

    return 10;
  }

  // =========================
  // ✅ FIRESTORE PROFILE LOAD
  // =========================

  Future<void> _loadProfile() async {
    setState(() => _loadingProfile = true);

    final data = await _profileService.getMyProfile();
    if (!mounted) return;

    if (data != null) {
      final ts = data['dob'];
      DateTime? dob;
      if (ts is Timestamp) dob = ts.toDate();

      final name = (data['name'] ?? 'Name Surname') as String;
      final gender = (data['gender'] ?? '-') as String;

      setState(() {
        _nameController.text = name;
        _gender = gender;
        _dob = dob;

        _initialName = name;
        _initialGender = gender;
        _initialDob = dob;
      });
    } else {
      // αν δεν υπάρχει doc ακόμη, defaults
      setState(() {
        _initialName = _nameController.text.trim();
        _initialGender = _gender ?? '-';
        _initialDob = _dob;
      });
    }

    setState(() => _loadingProfile = false);
  }

  // =========================
  // ✅ AUTO-SAVE ΜΟΝΟ ΤΟ FIELD ΠΟΥ ΑΛΛΑΞΕ
  // =========================

  Future<void> _autoSaveField(String field, dynamic value) async {
    try {
      await _profileService.updateMyProfile({
        field: value,
        'currentSemester': _currentSemester ?? 1,
      });

      if (!mounted) return;

      setState(() {
        if (field == 'name') _initialName = value as String;
        if (field == 'gender') _initialGender = value as String;
        if (field == 'dob') _initialDob = (value as Timestamp).toDate();
      });

      _showMessage(context, "Αποθηκεύτηκε!");
    } catch (e) {
      if (!mounted) return;
      _showMessage(context, "Σφάλμα αποθήκευσης: $e");
    }
  }

  // autosave name με debounce
  void _onNameChanged() {
    _nameDebounce?.cancel();
    _nameDebounce = Timer(const Duration(milliseconds: 600), () {
      final nameNow = _nameController.text.trim();
      if (_initialName != null && nameNow == _initialName) return;
      _autoSaveField('name', nameNow);
    });
  }

  String _dobText() {
    if (_dob == null) return '-';
    final d = _dob!;
    return "${d.day.toString().padLeft(2, '0')}/"
        "${d.month.toString().padLeft(2, '0')}/"
        "${d.year}";
  }

  // =========================

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double verticalGap = media.size.height * 0.02;
    final double fieldGap = media.size.height * 0.015;

    return Scaffold(
      backgroundColor: color12,

      body: Stack(
        children: [
          SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(media.size.width * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: verticalGap * 3),

                      const CenteredTitleBar(
                        title: 'Profile',
                        showBack: true,
                        icon: Icons.person,
                      ),

                      SizedBox(height: verticalGap),

                      if (_loadingProfile)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12.0),
                            child: CircularProgressIndicator(),
                          ),
                        ),

                      // ---------- FIELDS ----------
                      _ProfileField(
                        label: 'Name',
                        valueWidget: TextField(
                          controller: _nameController,
                          focusNode: _nameFocusNode,
                          decoration: const InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                          ),
                          style: smallTextStyle(),
                        ),
                        onEditTap: () => _nameFocusNode.requestFocus(),
                      ),

                      SizedBox(height: fieldGap),

                      _ProfileField(
                        label: 'Date of birth',
                        valueWidget: Text(_dobText(), style: smallTextStyle()),
                        onEditTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _dob ?? DateTime(2003, 10, 6),
                            firstDate: DateTime(1970),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setState(() => _dob = picked);

                            if (_initialDob != null && picked == _initialDob) {
                              return;
                            }

                            _autoSaveField('dob', Timestamp.fromDate(picked));
                          }
                        },
                      ),

                      SizedBox(height: fieldGap),

                      // ✅ Gender ίδιο μέγεθος με Name
                      _ProfileField(
                        label: 'Gender',
                        valueWidget: DropdownButton<String>(
                          value: _gender ?? '-',
                          underline: const SizedBox.shrink(),
                          isDense: true,
                          style: smallTextStyle(),
                          items: const [
                            DropdownMenuItem(
                              value: '-',
                              child: Text('-', style: TextStyle()),
                            ),
                            DropdownMenuItem(
                              value: 'Female',
                              child: Text('Female', style: TextStyle()),
                            ),
                            DropdownMenuItem(
                              value: 'Male',
                              child: Text('Male', style: TextStyle()),
                            ),
                            DropdownMenuItem(
                              value: 'Other',
                              child: Text('Other', style: TextStyle()),
                            ),
                          ],
                          selectedItemBuilder: (context) {
                            return ['-', 'Female', 'Male', 'Other']
                                .map((g) => Text(g, style: smallTextStyle()))
                                .toList();
                          },
                          onChanged: (v) {
                            setState(() => _gender = v);
                            if (v == null) return;

                            if (_initialGender != null && v == _initialGender) {
                              return;
                            }

                            // ✅ μην αποθηκεύεις "-" στο Firebase
                            if (v == '-') return;

                            _autoSaveField('gender', v);
                          },
                        ),
                      ),

                      SizedBox(height: fieldGap),

                      _ProfileField(
                        label: 'XP',
                        valueWidget: XpValueText(style: smallTextStyle()),
                      ),

                      SizedBox(height: fieldGap),

                      _ProfileField(
                        label: 'Current semester',
                        valueWidget: Text(
                          _currentSemester?.toString() ?? '-',
                          style: smallTextStyle(),
                        ),
                      ),

                      SizedBox(height: verticalGap * 1.2),

                      // ---------- BUTTONS ----------
                      _ProfileButton(
                        label: 'Profile Settings',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileSettingsPage(),
                            ),
                          );
                        },
                      ),

                      _ProfileButton(
                        label: 'Roadmap',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RoadmapPage(),
                            ),
                          );
                        },
                      ),
                      _ProfileButton(
                        label: 'History',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HistoryPage(),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: media.size.height * 0.08),
                    ],
                  ),
                ),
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

      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 3),
    );
  }
}

// ------------------------------------------------------------

class _ProfileField extends StatelessWidget {
  final String label;
  final Widget valueWidget;
  final VoidCallback? onEditTap;

  const _ProfileField({
    required this.label,
    required this.valueWidget,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double labelFontSize = media.size.height * 0.015;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: smallTextStyle().copyWith(fontSize: labelFontSize)),
        Row(
          children: [
            Expanded(child: valueWidget),
            if (onEditTap != null)
              IconButton(
                icon: const Icon(Icons.edit, size: 18, color: color8),
                onPressed: onEditTap,
              ),
          ],
        ),
        const Divider(color: color8),
      ],
    );
  }
}

// ------------------------------------------------------------

class _ProfileButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ProfileButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double gap = media.size.height * 0.01;
    final double buttonHeight = media.size.height * 0.07;
    final double radius = buttonHeight * 0.4;
    final double horizontalPad = media.size.width * 0.06;

    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: buttonHeight,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                color: color5,
                borderRadius: BorderRadius.circular(radius),
              ),
              padding: EdgeInsets.symmetric(horizontal: horizontalPad),
              child: Center(
                child: Text(label, style: mediumTextStyle(color: color8)),
              ),
            ),
          ),
        ),
        SizedBox(height: gap),
      ],
    );
  }
}
