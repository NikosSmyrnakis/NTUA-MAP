<p align="center">
  <img src="ntua_map/assets/icon.png" alt="NTUA Map logo" width="110">
</p>

<h1 align="center">NTUA Map</h1>

<p align="center"><b>English</b> · <a href="READMEgreek.md">Ελληνικά</a></p>

<p align="center">
  A campus companion app for students of the National Technical University of Athens, including
  an interactive campus map with indoor floor plans and voice search, an AI assistant for course and exam schedules,<br>
  live school events, NFC check-ins in lecture halls and a gamified rewards system with a leaderboard.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black" alt="Firebase">
  <img src="https://img.shields.io/badge/Gemini_API-8E75B2?logo=googlegemini&logoColor=white" alt="Gemini API">
  <img src="https://img.shields.io/badge/OpenStreetMap-7EBC6F?logo=openstreetmap&logoColor=white" alt="OpenStreetMap">
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" alt="Android">
</p>

<p align="center">
  <a href="#demo">Demo</a> ·
  <a href="#highlights">Highlights</a> ·
  <a href="#app-walkthrough">Walkthrough</a> ·
  <a href="#getting-started">Getting started</a> ·
  <a href="#changes-from-the-figma-design">Figma changes</a> ·
  <a href="#tech-stack">Tech stack</a>
</p>

---

## Demo

[![NTUA Map demo video](https://img.youtube.com/vi/GcfZFsOuiZo/hqdefault.jpg)](https://www.youtube.com/watch?v=GcfZFsOuiZo)

▶️ **[Watch the demo on YouTube](https://www.youtube.com/watch?v=GcfZFsOuiZo)** · 📱 **[Download the Android APK](https://drive.google.com/file/d/1Ae4IyA5qPXddWlNtxn5sQH2W-Q3PSjjJ/view?usp=sharing)**

<!-- Screenshots: upload images to docs/screenshots/ and uncomment this table
| Map | Floor plan | AI assistant | Roadmap |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/map.png" width="200"> | <img src="docs/screenshots/floor_plan.png" width="200"> | <img src="docs/screenshots/chatbot.png" width="200"> | <img src="docs/screenshots/roadmap.png" width="200"> |
-->

## Highlights

- 🗺️ **Interactive campus map** of the Zografou campus (OpenStreetMap) with live GPS location.
- 🏢 **Indoor floor plans** of the new ECE building, searchable by text or **voice** (Greek speech-to-text).
- 🤖 **AI assistant** powered by the Gemini API, grounded in the semester's course timetable and exam schedule.
- 🏆 **Gamification**: XP, a semester-by-semester roadmap with reward chests, and a leaderboard.
- 📡 **NFC check-ins** in lecture halls, for exact location where GPS is unreliable.
- 🐞 **Shake to report a bug**, with every report stored in the database.

## App walkthrough

### 🗺️ Map
- Explore the campus map and tap a circle marker to open the details of that building.
- Use the **search bar**, by typing or tapping the **microphone**, to find a building, floor or room and open its floor plan.
- Two map buttons: **Locate me** (jump to your position) and **Center me** (return to the campus).

### 📚 Central Library / ECE Library
- Tap the **open/closed** button to see the full weekly opening hours.
- Report **how crowded the library is**; reports are saved to the database.

### 🍽️ Student restaurant
- Scroll through the history of previous meals and posts.
- **Share** what is being served today and earn XP.

### 🏢 ECE building
- A floor plan for every floor, with details such as amphitheatres and restrooms, and pinch-to-zoom.

### 👥 Connect
- **Board**: leaderboard of all users ranked by score.
- **Events**: list of the ECE school's news and events with links to each one, synced daily.
- **Roadmap**: also reachable by long-pressing the XP bubble. Shows the student's current semester; when a chest is available it glows, and opening it gives XP.

### 🎁 Reward history
- Opens automatically after opening a chest, or from **Profile** in the settings.

### 🤖 AI assistant
- Knows the full course timetable and exam schedule of the current semester.
- Understands dates, so questions like *"What do I have tomorrow?"* work. Answers in Greek, and says so when the information is not in its data.

### ⚙️ Settings
- Edit profile details, notification settings, About, and Logout.

### 🐞 Bug reports
- Shake the phone to open a bug-report form. The report is saved together with the current screen, device model and app version.

### 🏆 Three ways to earn XP
1. **Share** the restaurant's meal of the day.
2. **Scan an NFC tag** on the wall of a lecture hall, which also registers your attendance.
3. **Open chests** from the Roadmap.

## Getting started

### Install on Android
1. Download [`NtuaMap-release.apk`](https://drive.google.com/file/d/1Ae4IyA5qPXddWlNtxn5sQH2W-Q3PSjjJ/view?usp=sharing) on your phone.
2. Open the file. If a security warning appears, allow installs from *Unknown sources / This source* for your file manager.
3. Tap **Install** and then **Open**.

### Sign in
1. An internet connection is required.
2. Choose **Sign in / Sign up** and follow the on-screen steps. Sign-up requires a university email (`@mail.ntua.gr`), which must be verified.

### Permissions
The app may ask for the following permissions. Each one enables the related feature:

| Permission | Used for |
|---|---|
| **Location** | Showing your position (GPS) and navigating the map |
| **Microphone** | Voice search on the map (speech-to-text) |
| **NFC** | Scanning NFC tags that confirm your exact location where GPS is unreliable |

## Changes from the Figma design

The app was first designed in Figma. During development we made the following changes to that design:

- **Reward history page**, reachable in two ways: right after opening a chest, or from the Profile.
- **Chest-opening page** with an animation that awards XP.
- **Bug reporting**: shaking the phone opens a report form, and every report is stored in the database.
- **One notification type**: pop-up notifications were merged into in-app notifications (chests, XP earned, updates). Users can still set their notification preferences.
- **Two map buttons** instead of a single *Locate me*: *Locate me* and *Center me*.
- **Pinch-to-zoom** on floor plans instead of zoom buttons.
- **Roadmap button** added to the Connect page.

## Tech stack

| Area | Technologies |
|---|---|
| App | Flutter (Dart), Material 3 |
| Backend | Firebase Authentication, Cloud Firestore |
| AI | Google Gemini API |
| Maps and location | flutter_map, OpenStreetMap tiles, geolocator |
| Device features | NFC (nfc_manager), speech-to-text, shake detection |
| Design | Figma |

### Architecture

```
                 ┌──► Firebase Authentication   (sign-up, login, email verification)
                 │
                 ├──► Cloud Firestore           (profiles, XP, leaderboard, posts, events, bug reports)
Flutter app ─────┤
                 ├──► Gemini API                (AI assistant + timetable reference file)
                 │
                 └──► OpenStreetMap tiles, GPS, NFC, microphone
```

### Project structure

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

### Building from source

Requirements:
- [Flutter](https://docs.flutter.dev/get-started/install) 3.38.3 (pinned with [FVM](https://fvm.app/))
- Android SDK 36.1.0
- your own Firebase project and a Gemini API key

```bash
git clone https://github.com/NikosSmyrnakis/NTUA-MAP.git
cd NTUA-MAP/ntua_map
flutter pub get
flutter run
```

## Team

Developed by a team of Electrical and Computer Engineering students at NTUA, as part of a university course project. See the [contributors](https://github.com/NikosSmyrnakis/NTUA-MAP/graphs/contributors).
