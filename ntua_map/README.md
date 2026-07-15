# NTUA Map

NTUA Map is an Android application designed to help students and visitors navigate the National Technical University of Athens campus and access useful campus information from one place.

The application combines campus navigation, building and room search, floor plans, indoor positioning support, academic information, community features, and a reward system.

> **Disclaimer:** NTUA Map is a student-built project and should not be considered an official NTUA service.

## Demo

- [Watch the video demo on YouTube](https://youtu.be/GcfZFsOuiZo?si=3uAnPd3kEEgvYdRk)
- [Download the Android APK](https://drive.google.com/file/d/1Ae4IyA5qPXddWlNtxn5sQH2W-Q3PSjjJ/view?usp=sharing)

## Main Features

### Campus Navigation

- Interactive map of the NTUA campus
- Building information and details
- Search for buildings and rooms
- Floor plans for supported buildings
- Current-location display and map centering
- Voice-assisted search
- NFC-based indoor positioning in areas where GPS may be unreliable

### Accounts and Personalization

- Email registration
- Email verification
- User profile management
- Notification preferences
- In-app notifications
- Logout and account settings

### Academic Assistant

- AI assistant for campus-related questions
- Timetable information
- Examination schedule information

### Campus Services

- Library opening schedule
- User-submitted library occupancy reports
- Restaurant menu and post history
- Sharing restaurant information
- Campus events with related links

### Community and Rewards

- User leaderboard
- XP-based progression system
- Semester roadmap
- Reward chests
- Reward history
- NFC check-ins
- XP rewards for selected in-app actions

### Feedback and Reliability

- Shake-to-report bug functionality
- Bug reports stored for later review

## Application Areas

### Campus Map

Users can explore the campus, select buildings, view available details, search for rooms or buildings, and open supported floor plans.

### Libraries

The application includes information for supported NTUA libraries, including opening schedules and user-submitted occupancy estimates.

### Restaurant

Users can browse restaurant-related posts or menu history and share available information through the application.

### Electrical and Computer Engineering Building

Supported floor plans include useful locations such as lecture halls, rooms, and restrooms.

### Events

The Events section presents available campus events and their related links.

### Leaderboard

The leaderboard ranks users according to their accumulated XP.

### Semester Roadmap

The roadmap shows the user's semester progression. Available reward chests can be opened to receive XP.

### Reward History

Users can review previously earned rewards from the profile settings or after opening a reward chest.

## Earning XP

Users can earn XP through supported activities, including:

1. Sharing restaurant information
2. Scanning supported NFC tags
3. Opening reward chests through the semester roadmap

## Required Permissions

Some features require Android permissions.

| Permission | Purpose |
|---|---|
| Location | Displays the user's position and supports navigation on the campus map |
| Microphone | Enables speech-to-text search |
| NFC | Reads supported NFC tags for indoor positioning and check-ins |
| Internet access | Required for account, map, database, assistant, and online content features |

The application can still be opened without granting every optional permission, but the related functionality may be unavailable.

## Installation

### Install the APK

1. Download the latest APK from the [Google Drive release link](https://drive.google.com/file/d/1Ae4IyA5qPXddWlNtxn5sQH2W-Q3PSjjJ/view?usp=sharing).
2. Open the downloaded file on an Android device.
3. If Android blocks the installation, allow installation from the selected browser or file manager.
4. Select **Install**.
5. Open the application and create an account or sign in.

An internet connection is required for the application's online functionality.

## Technology

- **Language:** Dart
- **Backend services:** Firebase
- **Platform:** Android

## Security Notes

- Do not commit private API keys, credentials, service-account files, or other secrets to the repository.
- Firebase configuration should be managed according to the project's deployment requirements.
- Public demo credentials should only be used if they belong to a dedicated test account with no sensitive information.

## Known Limitations

- Indoor positioning depends on the availability of supported NFC tags.
- GPS accuracy may vary across indoor and outdoor campus areas.
- Timetable, examination, restaurant, event, and building information depends on the data currently available to the application.
- Some floor plans and building details may only be available for supported campus locations.

## Future Improvements

Potential future work includes:

- Support for additional campus buildings and floor plans
- Improved indoor navigation
- More detailed accessibility information
- Improved search and recommendation features
- Additional campus services and live information
- Broader testing across Android devices

## Contributing

Contributions, bug reports, and suggestions are welcome.

When reporting a problem, include:

- Android device and version
- Steps required to reproduce the issue
- Expected behavior
- Actual behavior
- Screenshots or screen recordings, when available

## License

No open-source license is currently specified.

Unless a license is added to the repository, the source code remains protected by default copyright rules and may not be reused, modified, or redistributed without permission.
