![Ndahari – smart QR attendance](poster.png)

# Ndahari – Smart QR Attendance

**Ndahari** ("I am here!" in Kinyarwanda) lets university students check in to class by scanning a QR code that changes every 30 seconds, on campus only, so lecturers get honest attendance that nobody can fake from home.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Firebase Auth](https://img.shields.io/badge/Firebase_Auth-FFCA28?logo=firebase&logoColor=black)
![Cloud Firestore](https://img.shields.io/badge/Cloud_Firestore-FF6F00?logo=firebase&logoColor=white)
![State](https://img.shields.io/badge/State-setState_%2B_Streams-2F4156)
![Platforms](https://img.shields.io/badge/Platforms-Android_%7C_Web-567C8D)

[Demo](#demo) · [Download](#download) · [Features](#features) · [Screenshots](#screenshots) · [How it is built](#how-it-is-built) · [Run it yourself](#run-it-yourself)

---

## Why it matters

On paper attendance sheets, friends sign for absent friends, so paper attendance is fiction.
Ndahari puts a QR code on the projector that **changes every 30 seconds**. Students scan it **in the room**, the app checks they are **on campus**, and each student and each phone can check in **only once**. A photo of the code sent to someone at home is useless.

## Demo

[![Watch the demo](https://img.youtube.com/vi/VIDEO_ID/maxresdefault.jpg)](https://www.youtube.com/watch?v=VIDEO_ID)

The video shows one full journey: a lecturer creates a course and starts a class, a student signs up, joins the course and scans the QR code, their name appears live on the lecturer's screen, the lecturer closes the session and exports the list, and the attendance percentages update.

## Download

[![Download APK](https://img.shields.io/badge/Download-APK_v1.0.0-2F4156?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Gabriella-K/Smart_Attendance_mobileApp/releases/latest)

Scan the QR code with your phone, or open the [latest release](https://github.com/Gabriella-K/Smart_Attendance_mobileApp/releases/latest), download `ndahari-v1.0.0.apk` and install it (allow "Install unknown apps" if Android asks).

## Features

**For students**
- Sign up as a student with first name, last name and student ID; log in; reset a forgotten password
- Join a course with the 6-character code from the lecturer
- Home card that greets you by name and knows if your class is live: "Ready to check in?", "You're in!" or "No class right now"
- Scan the QR code on the projector to check in (camera + location)
- Attendance percentage per course, with a progress ring
- Warning when attendance in a course falls below 75%
- History of every check-in, marked Present or Late

**For lecturers**
- Create courses; each gets a join code to share (copy with one tap)
- Start a class: the QR code changes every 30 seconds on the projector
- Watch the list of students grow live, with Present / Late
- Close the session; students who came more than 10 minutes late are marked Late
- Export a session's attendance list as text
- Attendance percentage of every student per course, lowest first
- History of all past sessions

**For everyone**
- Animated splash screen and onboarding slides (first visit only, can be skipped)
- Light mode, dark mode, or follow the system
- Bottom navigation: Home · Courses · Scan / Start class · History · Profile

## Anti-cheating (the hard part)

The checks run in the app **and again in the Firestore security rules on Google's servers**, so a modified app cannot skip them.

| Cheat | What stops it |
|---|---|
| A friend sends a photo of the QR code to someone at home | The code expires after 30 seconds, and the phone must be on campus |
| Reading the code from the database | The secret code is stored in `sessionCodes`, which only the lecturer can read |
| One phone checks in several friends (log out, log in) | A device lock: one phone can check in only one student per session |
| Checking in twice | The check-in id is `sessionId_studentId`, so only one can exist |
| Changing the phone clock to avoid "late" | The check-in time must equal the server's time |

**Honest students are not wrongly blocked:** the previous code is still accepted for 10 seconds after it changes, weak GPS gets up to 100 m of margin, and every refusal says exactly why ("You seem to be 2,300 m from campus").

## Screenshots

**Start**

<img src="screenshots/splash.png" width="230"> <img src="screenshots/onboarding.png" width="230"> <img src="screenshots/login.png" width="230"> <img src="screenshots/signup_dark.png" width="230">

**Student**

<img src="screenshots/student_home_dark.png" width="230"> <img src="screenshots/student_courses.png" width="230"> <img src="screenshots/scan.png" width="230">

**Lecturer**

<img src="screenshots/lecturer_home.png" width="230"> <img src="screenshots/live_session.png" width="230"> <img src="screenshots/live_session_dark.png" width="230">

**Dark mode**

<img src="screenshots/splash_dark.png" width="230"> <img src="screenshots/lecturer_home_dark.png" width="230"> <img src="screenshots/student_courses_dark.png" width="230">

## How it is built

| Part | Choice |
|---|---|
| Framework | Flutter (Dart), Material 3 |
| Backend | Firebase Authentication (email/password) and Cloud Firestore |
| Security | Firestore security rules ([`firestore.rules`](firestore.rules)) |
| State management | Built-in Flutter: `setState`, `StreamBuilder` / `FutureBuilder` for live Firestore data, and a `ValueNotifier` for the theme |
| Packages | `firebase_core`, `firebase_auth`, `cloud_firestore`, `qr_flutter`, `mobile_scanner`, `geolocator`, `lottie`, `shared_preferences`, `google_fonts` |
| Design | Manrope font, navy / teal / sky palette, light and dark themes through a `ThemeExtension` |

### Firestore data

| Collection | One document is | Main fields |
|---|---|---|
| `users/{uid}` | a person | firstName, lastName, email, role, studentId |
| `courses/{id}` | a course | name, code, lecturerId, studentIds[] |
| `sessions/{id}` | one class meeting | courseId, lecturerId, startedAt, isOpen, lateAfterMinutes |
| `sessionCodes/{sessionId}` | the secret QR code (lecturer only) | code, prevCode, updatedAt |
| `checkins/{sessionId_uid}` | a student present at a class | sessionId, courseId, studentId, checkedInAt, lat, lng, deviceId |
| `deviceLocks/{sessionId_deviceId}` | "this phone was used by this student" | studentId |

### Folder structure (layers)

```
lib/
├── main.dart              # starts Firebase, light/dark theme
├── core/                  # shared: colours, theme, constants, navigation, helpers
├── models/                # plain Dart classes, one per Firestore document type
├── services/              # the ONLY layer that talks to Firebase (auth, attendance)
├── widgets/               # reusable UI: buttons, cards, bottom bar, hero card
└── screens/               # one file per screen
    ├── auth/              # login, sign up, welcome
    ├── student/           # shell + Home, Courses, History, Scan
    ├── lecturer/          # shell + Home, Courses, History, Live session, Course report
    └── common/            # Profile
assets/
├── images/                # logo layers
├── animations/            # Lottie animations
└── fonts/                 # Manrope
```

**The rule:** screens call services, services talk to Firebase, models describe the data. Screens never call Firebase directly.

## Run it yourself

**You need:** Flutter (stable), a Firebase project, and Node.js (for the Firebase CLI).

```bash
git clone https://github.com/GITHUB_USERNAME/REPO_NAME.git
cd REPO_NAME
flutter pub get
```

**Set up Firebase**

1. In the [Firebase console](https://console.firebase.google.com), create a project, then enable **Authentication → Email/Password** and create a **Firestore Database**.
2. Connect the app:
   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   flutterfire configure      # choose your project, tick android and web
   ```
3. In **Firestore → Rules**, paste the contents of [`firestore.rules`](firestore.rules) and publish.
4. Set your campus position in `lib/core/constants.dart` (`campusLat`, `campusLng`) **and** the same area in `onCampus()` in the rules.

**Run**

```bash
flutter run -d chrome      # web
flutter run                # Android phone or emulator
```

**Build the APK**

```bash
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk
```

> On a phone browser, the camera and location only work on an `https://` link. To test the web version on a phone, deploy it with `flutter build web` and `firebase deploy --only hosting`.

## Author

**UCYEYE Gabriella** – Student ID **27673**
Software Engineering, Adventist University of Central Africa (AUCA)
Mobile Programming capstone, AUCA Innovation Center, 2026
