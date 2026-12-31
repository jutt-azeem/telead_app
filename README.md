# Telead E-Learning Mobile App (LMS)

E-learning app built with Flutter and Firebase.
Project Code: TN-LMS-2026-FLUTTER-AI | TechNexus Virtual University Internship

## Team
- **Malik Azeem**: Flutter developer (frontend and Firebase)
- **Muhammad Arif**: AI developer (FastAPI backend, separate)

## Features
- Splash, onboarding, email and Google sign-in, profile setup, PIN and fingerprint
- Home, categories, search and filters, mentors, bookmarks, notifications
- Course details, curriculum, reviews
- Simulated payment, transactions and barcode e-receipt
- My Courses, progress tracking, video player, PDF certificate
- Mentor chat (Firestore), AI tutor chat and call UI
- AI recommendations, search and lesson summary, with fallbacks
- Profile and settings screens

## Tech Stack
Flutter (Dart), Riverpod, Firebase (Auth, Cloud Firestore, Storage)

## Structure
```
lib/
├── core/       constants, data, models, screens, services, theme, widgets
├── features/   splash, onboarding, auth, home, course, payment, my_courses, profile
├── firebase_options.dart
└── main.dart
```

## Run
```
flutter pub get
flutter run
```
With a live AI backend:
```
flutter run --dart-define=AI_BASE_URL=https://your-api-url
```

## Release Build
Create `android/key.properties` and a keystore (neither is committed), then:
```
flutter build apk --release
flutter build appbundle --release
```
Firestore security rules are in `firestore.rules`.

## Known Issues
- Profile photo upload fails (Firebase Storage)
- Live AI API not connected; fallback responses are used
- Some Home and discovery screens use sample data
- Apple Sign-In and Dark Mode show "Coming soon"
- Photo/video upload on Write Review is not built

See `QA_CHECKLIST.md` for test results.