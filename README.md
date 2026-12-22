# ABC Travels

An offline-first Flutter tourist app for Sri Lanka, developed for SE 3303 Mobile Application Development.

## Features
- Register and log in (Firebase Authentication)
- Browse and filter 38 Sri Lankan destinations
- Save favourite places
- Plan day-by-day trips and track expenses in LKR
- Map of destinations (OpenStreetMap)
- One-tap emergency contacts and an offline help assistant
- Works offline with Cloud Firestore's local cache

## Run the project
1. Install Flutter and Android Studio.
2. Run `flutter pub get`.
3. Run `flutterfire configure` to connect your own Firebase project, and publish the rules in `firestore.rules`.
4. Run `flutter run`.

See the Programmer Guide (section 3.4 of the report) for full details.