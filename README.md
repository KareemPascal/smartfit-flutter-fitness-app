# SmartFit: Flutter Workout Planner & Gym Finder

A cross-platform Flutter app that builds personalised workout splits, tracks
sessions and weekly check-ins, and finds nearby gyms on a map.

- **Architecture:** MVVM with `provider` (`lib/models`, `lib/viewmodels`, `lib/views`, `lib/services`)
- **Backend:** Firebase Auth (email + Google Sign-In) and Cloud Firestore
- **Workout generator:** splits chosen from goal, experience and available days, with weekly volume per muscle group
- **Gym finder:** `flutter_map` + Mapbox tiles and geocoding, `geolocator`, directions via `url_launcher`
- **Tests:** unit and full user-flow tests with `mockito` (`flutter test`: 6/6 passing)

| Use cases | Workout flow |
|---|---|
| ![Use case diagram](docs/use_case_diagram.png) | ![Activity diagram](docs/activity_diagram.png) |

## Run it

```bash
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure                      # generates lib/firebase_options.dart for YOUR Firebase project
flutter run --dart-define=MAPBOX_TOKEN=pk.your_public_token
flutter test
```

Deploy the included security rules (owner-only access; health data requires
consent) with `firebase deploy --only firestore:rules`.

**Privacy & security:** each account can only read and write its own data.
Health data is stored only after explicit consent. Logout ends both the
Firebase and Google sessions, and view models clear user data whenever the
account changes. Logs never contain personal data, tokens or locations.

No credentials are committed. The Firebase config is generated locally and the
Mapbox token is supplied at build time. Restrict that token to your app in the
Mapbox dashboard.

## Licence

© Kareem Zakaria, All Rights Reserved (see [LICENSE](LICENSE)).
