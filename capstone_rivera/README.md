# Class Schedule / Timetable Viewer

**Course:** CSIT284 Capstone
**Project:** X7 – Class Schedule / Timetable Viewer
**Name:** Zaldy Kid D. Rivera
**Workstation Number:** WS37

## Project Description
A Flutter app that lets a student view and manage one section's class
schedule. It has a **Today** home screen with a "next class" banner, a
**Weekly** timetable with a tab for each day, a **class detail** screen, and
an **add/edit** form. Data is stored in Firebase Realtime Database.

## Features
- Today's classes with a next-class banner and Now / Done status
- Weekly timetable (Mon–Sat tabs)
- **Create** a class (add form with validation)
- **Read** classes from Firebase (Today and Week screens, refresh button)
- **Update** a class (edit form)
- **Delete** a class (with confirmation)
- "Load sample schedule" button that uploads 12 dummy classes to Firebase
- Reminder toggle in the app bar
- Polished UI: color-coded courses, subject icons, gradient next-class banner with progress bar, staggered list animations, and light/dark theme
- Custom icon and color for each class (20 icons, 10 colors, or Auto)
- Add/Edit form with live preview, quick duration chips and animated time cards
- Per-class notes, plus quiz / exam / deadline heads-ups with dates, shown as a
  banner on the Today screen, badges on class cards, and a launch popup when
  something is due today or tomorrow
- Add one class to several days at once, with its own start and end time for
  each day (copy times to all days with one tap)
  ![alt text](image-1.png)

## Tech
- Flutter, Material 3
- Firebase Realtime Database, accessed through its REST API with the `http`
  package (the school PCs cannot enable Windows Developer Mode, which the
  Firebase SDK plugins require)

## Scope
One section only • no authentication • single role

## Project Structure
```
lib/
├── main.dart
├── models/    class_session.dart
├── screens/   home_shell, today_screen, weekly_screen,
│              class_detail_screen, add_edit_class_screen
├── widgets/   session_card, next_class_banner, empty_state
├── data/      seed_data.dart (12 sample classes)
└── services/  firebase_config, schedule_repository,
               schedule_store, notification_service
```

## Status
- [x] Screens, navigation and dummy data
- [x] Firebase Realtime Database integration with full CRUD
- [ ] Push notifications 10 minutes before class (planned, needs Developer Mode)
- [ ] Final polish and demo video

## How to Run
1. Create a Firebase Realtime Database and put its URL in
   `lib/services/firebase_config.dart`
2. Run:
```
flutter pub get
flutter run -d chrome
```

## Demo Video
(link here)