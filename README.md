# GymBench

GymBench is a Flutter exercise reference app for students and gym users who need
exercise instructions where internet access is unreliable. It fetches real
exercise data from ExerciseDB and saves the last successful list with Hive.

## Features

- Exercise list with target muscles and equipment.
- Detail screen with secondary muscles, body parts and full instructions.
- Favorites saved separately from the exercise-list cache.
- Loading, empty and error states with Retry.
- Cached exercises after a failed request, including after restarting the app.
- Offline / cached data indicator with the saved timestamp.
- Pull-to-refresh without hiding existing exercises.
- Layouts checked at 320 logical pixels with doubled text size.

## API and attribution

**Exercise data by AscendAPI / ExerciseDB Free V1.**

- [API documentation](https://oss.exercisedb.dev/docs)
- Endpoint: `https://oss.exercisedb.dev/api/v1/exercises?limit=20`
- Public endpoint; no API key is configured in the app.
- The Free V1 documentation permits noncommercial use and requires attribution.
  Review the provider's current terms before publishing or monetizing the app.

The app loads the first 20 exercises rather than the entire catalog. It retains
GIF URLs in the model but currently displays text instructions; images and GIFs
are not downloaded or cached.

## Members and contribution areas

The repository's commits record these implementation areas. Each member should
review and explain the code they contributed during the individual defense.

| Member | Contribution areas |
| --- | --- |
| Frince Nacion | Exercise parsing and API repository, favorites storage, Hive list cache, app initialization and Android configuration |
| sachie34 | Initial scaffold, Provider loading/refresh state, exercise details, screen layout polish |
| revidnavi | Reusable cards, list states, Favorites screen, navigation, offline banner, refresh UI, screenshots and documentation |

## Run

Use Flutter stable with Dart 3.3 or later, compatible with the constraints in
`pubspec.yaml`. Final automated verification used Flutter 3.47.4 / Dart 3.13.3.

```sh
flutter pub get
flutter run
```

For a browser demo, use a fixed port and keep the same browser profile:

```sh
flutter run -d chrome --web-port=7357
```

Hive uses browser storage on web. Changing the origin, clearing site data, or
using a new temporary browser profile can remove access to the previous cache.

## Validate

```sh
flutter analyze
flutter test
```

The combined Day 5 verification copy passed analysis and 51 tests. The screenshot
capture test is opt-in and is skipped during the normal test run. Coverage
includes API parsing, failures/timeouts, cache reopening and corruption,
favorites persistence, navigation, refresh gestures and enlarged text.

## Offline behavior

The app tries ExerciseDB with a 10-second timeout. A failed request falls back to
the last valid cached exercise list. The banner indicates cached content, which
can also result from server failure or rate limiting; it is not a connectivity
sensor. Successful refresh replaces the cache and clears cached status.

When no valid cache exists, an error and Retry button appear. Failed refresh
keeps already loaded content visible. A cache-write failure leaves fresh data
visible with a warning that it could not be saved. Favorites store full exercise
records, allowing their details to open without another API request.

## Android APK

APK creation and Android device testing were skipped for this final pass at the
project owner's request. No new APK is included. With an Android SDK configured:

```sh
flutter build apk --release
```

The output will be `build/app/outputs/flutter-apk/app-release.apk`. Install it on
an Android device and complete the offline reopening checks in
[the demo checklist](docs/DEMO_CHECKLIST.md) before claiming the mobile test passes.
The current Gradle release configuration uses the development signing key.

## Screenshots

These are rendered Flutter UI previews at 390 × 844 logical pixels, using a
captured ExerciseDB response and controlled loading/error/cache states. They
illustrate the real widgets; they are not evidence of an Android airplane-mode
test. The offline preview uses a fixed saved timestamp for reproducibility.

| Exercise list | Exercise details |
| --- | --- |
| ![Exercise list](screenshots/list.png) | ![Exercise details](screenshots/detail.png) |

| Favorites | Offline cached list |
| --- | --- |
| ![Favorites](screenshots/favorites.png) | ![Offline cached list](screenshots/offline.png) |

| Loading | Error without saved data |
| --- | --- |
| ![Loading](screenshots/loading.png) | ![Error](screenshots/error.png) |

To regenerate, provide the path to a readable Roboto regular font file:

```sh
for scene in list detail favorites offline loading error; do
  flutter test test/capture_screenshots_test.dart --dart-define=CAPTURE_SCREENSHOTS=true --dart-define=SCREENSHOT_SCENE="$scene" --dart-define=SCREENSHOT_FONT=/absolute/path/to/Roboto-Regular.ttf
done
```

## Demo and submission

Use [the demo checklist](docs/DEMO_CHECKLIST.md) for browser and Android steps,
individual explanation prompts, and the remaining submission checks.
