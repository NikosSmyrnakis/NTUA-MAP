<p align="center">
  <img src="ntua_map/assets/icon.png" alt="NTUA Map logo" width="110">
</p>

<h1 align="center">NTUA Map</h1>

<p align="center"><b>English</b> · <a href="README.el.md">Ελληνικά</a></p>

<p align="center">
  A campus companion app for students of the National Technical University of Athens:<br>
  interactive campus map, indoor floor plans, an AI assistant for course and exam schedules,<br>
  and a gamified rewards system.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black" alt="Firebase">
  <img src="https://img.shields.io/badge/Gemini_API-8E75B2?logo=googlegemini&logoColor=white" alt="Gemini API">
  <img src="https://img.shields.io/badge/OpenStreetMap-7EBC6F?logo=openstreetmap&logoColor=white" alt="OpenStreetMap">
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" alt="Android">
</p>

---

## Demo

[![NTUA Map demo video](https://img.youtube.com/vi/GcfZFsOuiZo/hqdefault.jpg)](https://www.youtube.com/watch?v=GcfZFsOuiZo)

▶️ **[Watch the demo on YouTube](https://www.youtube.com/watch?v=GcfZFsOuiZo)** · 📱 **[Download the Android APK](https://drive.google.com/file/d/1Ae4IyA5qPXddWlNtxn5sQH2W-Q3PSjjJ/view?usp=sharing)**

<!-- Screenshots: add images to docs/screenshots/ and uncomment this table
| Map | Floor plan | AI assistant | Roadmap |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/map.png" width="200"> | <img src="docs/screenshots/floor_plan.png" width="200"> | <img src="docs/screenshots/chatbot.png" width="200"> | <img src="docs/screenshots/roadmap.png" width="200"> |
-->

## Features

### 🗺️ Campus map
- Interactive map of the Zografou campus based on OpenStreetMap, with live GPS location.
- Tappable building markers that open details: opening hours with a live open/closed status, photos and quick actions.
- **Indoor floor plans** for the new ECE building, with zoomable maps of every floor (amphitheatres, restrooms and more).
- **Search by text or voice** (Greek speech-to-text) for buildings, floors and rooms.

### 🤖 AI assistant
- Chatbot powered by the **Gemini API**, grounded in a structured reference file with the semester's course timetable and exam schedule.
- Date-aware: understands questions like *"What do I have tomorrow?"*, answers in Greek and says so when the information is not in its data.

### 🏆 Gamification
- Earn **XP** by sharing the daily menu of the student restaurant, scanning **NFC tags** in lecture halls and opening reward chests.
- **Roadmap** of the student's academic journey, semester by semester, with chests that unlock over time.
- **Leaderboard** ranking all users by XP, plus a reward history.

### 👥 Community and campus life
- Student restaurant feed: see and share what is being served today.
- Libraries: opening hours, and crowd-sourced reports of how full each library is.
- **Events** feed, synced daily from the ECE school's news and events.
- In-app notifications for XP, rewards and app updates.

### 🔐 Accounts and quality
- Sign-up and login restricted to verified university emails (`@mail.ntua.gr`) with Firebase Authentication.
- **Shake to report a bug**: the report is saved together with the current screen, device model and app version.

## Tech stack

| Area | Technologies |
|---|---|
| App | Flutter (Dart), Material 3 |
| Backend | Firebase Authentication, Cloud Firestore |
| AI | Google Gemini API |
| Maps and location | flutter_map, OpenStreetMap tiles, geolocator |
| Device features | NFC (nfc_manager), speech-to-text, shake detection |
| Design | Figma |

## Architecture

```
                 ┌──► Firebase Authentication   (sign-up, login, email verification)
                 │
                 ├──► Cloud Firestore           (profiles, XP, leaderboard, posts, events, bug reports)
Flutter app ─────┤
                 ├──► Gemini API                (AI assistant + timetable reference file)
                 │
                 └──► OpenStreetMap tiles, GPS, NFC, microphone
```

## Project structure

```
ntua_map/lib/
├── map_page/     # map, markers, building sheets, floor plans, search
├── connect/      # leaderboard, events, NFC scanning
├── settings/     # profile, roadmap, chests, notifications
├── services/     # auth, XP and rewards, notifications, events sync
├── bug_report/   # shake-to-report
├── chat_screen.dart   # AI assistant
└── main.dart
```

## Running the project

The Android APK above is the quickest way to try the app (an internet connection is required).

To build it from source you need:
- [Flutter](https://docs.flutter.dev/get-started/install) 3.38.3 (pinned with [FVM](https://fvm.app/))
- Android SDK 36
- your own Firebase project and a Gemini API key

```bash
git clone https://github.com/NikosSmyrnakis/NTUA-MAP.git
cd NTUA-MAP/ntua_map
flutter pub get
flutter run
```

## Team

Developed by a team of Electrical and Computer Engineering students at NTUA, as part of a university course project. See the [contributors](https://github.com/NikosSmyrnakis/NTUA-MAP/graphs/contributors).
