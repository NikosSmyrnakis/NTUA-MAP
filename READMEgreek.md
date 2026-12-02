<p align="center">
  <img src="ntua_map/assets/icon.png" alt="Λογότυπο NTUA Map" width="110">
</p>

<h1 align="center">NTUA Map</h1>

<p align="center"><a href="README.md">English</a> · <b>Ελληνικά</b></p>

<p align="center">
  Εφαρμογή για τους φοιτητές του Εθνικού Μετσόβιου Πολυτεχνείου:<br>
  διαδραστικός χάρτης της Πολυτεχνειούπολης, κατόψεις κτιρίων, AI βοηθός για το ωρολόγιο πρόγραμμα<br>
  και την εξεταστική, και σύστημα επιβράβευσης με πόντους.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black" alt="Firebase">
  <img src="https://img.shields.io/badge/Gemini_API-8E75B2?logo=googlegemini&logoColor=white" alt="Gemini API">
  <img src="https://img.shields.io/badge/OpenStreetMap-7EBC6F?logo=openstreetmap&logoColor=white" alt="OpenStreetMap">
  <img src="https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white" alt="Android">
</p>

---

## Παρουσίαση

[![Βίντεο παρουσίασης NTUA Map](https://img.youtube.com/vi/GcfZFsOuiZo/hqdefault.jpg)](https://www.youtube.com/watch?v=GcfZFsOuiZo)

▶️ **[Δείτε το βίντεο στο YouTube](https://www.youtube.com/watch?v=GcfZFsOuiZo)** · 📱 **[Κατεβάστε το Android APK](https://drive.google.com/file/d/1Ae4IyA5qPXddWlNtxn5sQH2W-Q3PSjjJ/view?usp=sharing)**

<!-- Screenshots: προσθέστε εικόνες στο docs/screenshots/ και ενεργοποιήστε τον πίνακα
| Χάρτης | Κάτοψη | AI βοηθός | Roadmap |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/map.png" width="200"> | <img src="docs/screenshots/floor_plan.png" width="200"> | <img src="docs/screenshots/chatbot.png" width="200"> | <img src="docs/screenshots/roadmap.png" width="200"> |
-->

## Λειτουργίες

### 🗺️ Χάρτης
- Διαδραστικός χάρτης της Πολυτεχνειούπολης Ζωγράφου με βάση το OpenStreetMap, με τη θέση του χρήστη μέσω GPS.
- Σημεία κτιρίων που ανοίγουν λεπτομέρειες: ωράριο λειτουργίας με ένδειξη ανοιχτό/κλειστό τώρα, φωτογραφίες και γρήγορες ενέργειες.
- **Κατόψεις** για το νέο κτίριο Ηλεκτρολόγων, με δυνατότητα ζουμ σε κάθε όροφο (αμφιθέατρα, τουαλέτες κ.ά.).
- **Αναζήτηση με κείμενο ή φωνή** (αναγνώριση ομιλίας στα ελληνικά) για κτίρια, ορόφους και αίθουσες.

### 🤖 AI βοηθός
- Chatbot με το **Gemini API**, που απαντά με βάση ένα δομημένο αρχείο με το ωρολόγιο πρόγραμμα και το πρόγραμμα εξεταστικής του εξαμήνου.
- Γνωρίζει την τρέχουσα ημερομηνία, οπότε καταλαβαίνει ερωτήσεις όπως *«Τι μάθημα έχω αύριο;»*. Απαντά στα ελληνικά και το λέει όταν μια πληροφορία δεν υπάρχει στα δεδομένα του.

### 🏆 Πόντοι και επιβραβεύσεις
- Ο χρήστης κερδίζει **XP** όταν μοιράζεται το μενού της Λέσχης, όταν σκανάρει **NFC tags** στις αίθουσες και όταν ανοίγει σεντούκια.
- **Roadmap** της φοιτητικής πορείας ανά εξάμηνο, με σεντούκια που ξεκλειδώνουν με τον χρόνο.
- **Κατάταξη** όλων των χρηστών με βάση τους πόντους τους, και ιστορικό επιβραβεύσεων.

### 👥 Ζωή στο Πολυτεχνείο
- Λέσχη: δείτε και μοιραστείτε τι φαγητό έχει σήμερα.
- Βιβλιοθήκες: ωράριο λειτουργίας και δηλώσεις των χρηστών για το πόσο γεμάτη είναι η κάθε βιβλιοθήκη.
- **Εκδηλώσεις** της Σχολής Ηλεκτρολόγων, που ενημερώνονται καθημερινά.
- Ειδοποιήσεις μέσα στην εφαρμογή για πόντους, επιβραβεύσεις και ενημερώσεις.

### 🔐 Λογαριασμοί και αναφορά σφαλμάτων
- Εγγραφή και σύνδεση μόνο με επιβεβαιωμένο πανεπιστημιακό email (`@mail.ntua.gr`), μέσω Firebase Authentication.
- **Κουνήστε το κινητό για αναφορά σφάλματος**: η αναφορά αποθηκεύεται μαζί με την τρέχουσα οθόνη, το μοντέλο της συσκευής και την έκδοση της εφαρμογής.

## Τεχνολογίες

| Τομέας | Τεχνολογίες |
|---|---|
| Εφαρμογή | Flutter (Dart), Material 3 |
| Backend | Firebase Authentication, Cloud Firestore |
| AI | Google Gemini API |
| Χάρτης και τοποθεσία | flutter_map, OpenStreetMap, geolocator |
| Λειτουργίες συσκευής | NFC (nfc_manager), αναγνώριση ομιλίας, ανίχνευση κουνήματος |
| Σχεδιασμός | Figma |

## Αρχιτεκτονική

```
                 ┌──► Firebase Authentication   (εγγραφή, σύνδεση, επιβεβαίωση email)
                 │
                 ├──► Cloud Firestore           (προφίλ, XP, κατάταξη, αναρτήσεις, εκδηλώσεις, αναφορές σφαλμάτων)
Εφαρμογή Flutter ┤
                 ├──► Gemini API                (AI βοηθός + αρχείο προγράμματος)
                 │
                 └──► Χάρτης OpenStreetMap, GPS, NFC, μικρόφωνο
```

## Δομή του project

```
ntua_map/lib/
├── map_page/     # χάρτης, σημεία κτιρίων, λεπτομέρειες, κατόψεις, αναζήτηση
├── connect/      # κατάταξη, εκδηλώσεις, σκανάρισμα NFC
├── settings/     # προφίλ, roadmap, σεντούκια, ειδοποιήσεις
├── services/     # σύνδεση, πόντοι και επιβραβεύσεις, ειδοποιήσεις, συγχρονισμός εκδηλώσεων
├── bug_report/   # αναφορά σφάλματος με κούνημα
├── chat_screen.dart   # AI βοηθός
└── main.dart
```

## Εγκατάσταση

Ο πιο γρήγορος τρόπος να δοκιμάσετε την εφαρμογή είναι το Android APK παραπάνω (απαιτείται σύνδεση στο internet):

1. Κατεβάστε το APK στο κινητό σας και ανοίξτε το.
2. Αν εμφανιστεί μήνυμα ασφαλείας, επιτρέψτε την εγκατάσταση από «Άγνωστες πηγές».
3. Πατήστε Εγκατάσταση και μετά Άνοιγμα, και κάντε εγγραφή με το πανεπιστημιακό σας email.

Για να το κάνετε build από τον κώδικα χρειάζεστε:
- [Flutter](https://docs.flutter.dev/get-started/install) 3.38.3 (ορισμένο με [FVM](https://fvm.app/))
- Android SDK 36
- δικό σας project στο Firebase και κλειδί για το Gemini API

```bash
git clone https://github.com/NikosSmyrnakis/NTUA-MAP.git
cd NTUA-MAP/ntua_map
flutter pub get
flutter run
```

## Ομάδα

Αναπτύχθηκε από ομάδα φοιτητών της Σχολής Ηλεκτρολόγων Μηχανικών και Μηχανικών Υπολογιστών του ΕΜΠ, στο πλαίσιο μαθήματος. Δείτε τους [contributors](https://github.com/NikosSmyrnakis/NTUA-MAP/graphs/contributors).
