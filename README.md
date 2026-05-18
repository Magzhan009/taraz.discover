# Taraz Discover
> A mobile tourism platform for Taraz, Kazakhstan

Taraz Discover helps visitors and locals explore Taraz through curated places, live Google Maps markers, cultural events, saved destinations, and community reviews. The app is built in Flutter with Firebase Auth, Cloud Firestore, Firebase Storage, and Google Maps.

## About the App
Taraz is one of Kazakhstan's oldest cities, but visitors often have to piece together information from scattered social posts and generic map results. Taraz Discover brings historical sites, food spots, parks, entertainment venues, and local events into one mobile experience with authentication, CRUD management, and directions.

## Features
- Interactive Google Maps with real Firestore place markers
- Firebase Auth with Email/Password and Google Sign-In
- Welcome email flow via Firestore Trigger Email or Cloud Functions
- Browse places by category with responsive search and filtering
- Upcoming events feed with category tabs
- Full CRUD for places and reviews
- Saved places and user profile management
- Firebase Storage uploads for avatars, places, and event images
- Onboarding sheet for first launch
- Release APK generation and custom launcher icon

## Screenshots
Design previews used to match the implemented app:

| Login / Home | Map | Events | Place Detail |
|---|---|---|---|
| ![Home](docs/screenshots/screen-1.png) | ![Map](docs/screenshots/screen-2.png) | ![Events](docs/screenshots/screen-3.png) | ![Place Detail](docs/screenshots/screen-4.png) |

## Tech Stack

| Technology | Purpose |
|------------|---------|
| Flutter | Cross-platform mobile app |
| Firebase Auth | Email/password and Google authentication |
| Cloud Firestore | Main database for users, places, events, and reviews |
| Firebase Storage | Avatar and image uploads |
| Google Maps Flutter | Interactive map experience |
| Google Sign-In | OAuth sign-in |
| Geolocator | Current location |
| URL Launcher | Open directions in Google Maps |

## Project Structure
```text
lib/
  models/
  screens/
  services/
  theme/
  widgets/
functions/
  index.js
```

## Getting Started

### Prerequisites
- Flutter SDK 3.x
- Android Studio or VS Code
- Firebase project
- Google Maps Android API key
- Android device or emulator

### Installation
```bash
git clone https://github.com/yourusername/taraz-discover
cd taraz_discover_mvp
flutter pub get
```

### Firebase Setup
1. Create a Firebase project in `console.firebase.google.com`.
2. Enable Authentication providers:
   - Email/Password
   - Google
3. Create a Firestore database in production or test mode.
4. Create Firebase Storage.
5. Place `google-services.json` in `android/app/`.
6. Keep the Android package name as `kz.taraz.discover`.
7. If you also target iOS, add a matching `GoogleService-Info.plist` and update bundle IDs.

### Google Maps Setup
1. Enable the Maps SDK for Android in Google Cloud Console.
2. Open [android/app/src/main/AndroidManifest.xml](android/app/src/main/AndroidManifest.xml).
3. Replace `YOUR_GOOGLE_MAPS_API_KEY` with a real key.

### Welcome Email Setup
Two supported options are included:

1. Firestore Trigger Email extension
   - Install Firebase's Trigger Email extension.
   - Configure a sender account.
   - The app already writes welcome-email jobs to the `mail` collection on registration.

2. Cloud Functions
   - Go to the [functions](functions) folder.
   - Add Gmail SMTP credentials as Firebase config or environment variables.
   - Deploy with:
```bash
cd functions
npm install
firebase deploy --only functions
```

### Firestore Collections
```text
users/{uid}
places/{placeId}
events/{eventId}
reviews/{reviewId}
users/{uid}/saved_places/{placeId}
mail/{messageId}
```

## Run the App
```bash
flutter run
```

## Build APK
```bash
flutter clean
flutter pub get
dart run flutter_launcher_icons
flutter build apk --release
```

Release APK output:
```text
build/app/outputs/flutter-apk/app-release.apk
```

## Sample Admin Flow
- Mark a user document with `isAdmin: true` in Firestore.
- Sign in as that user.
- Open Profile and tap `Seed Sample Data` to insert starter places and events.
- The Events tab will also expose the `Add Event` FAB for admins.

## Download APK
After building locally, attach `build/app/outputs/flutter-apk/app-release.apk` to a GitHub Release and link it here.

## Team
- Your Name — Developer

## License
MIT
