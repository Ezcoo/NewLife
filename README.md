# NewLife

NewLife is a cross-platform app for people who are going through a difficult time and want help getting back on track.

The goal is to make it easier to figure out what needs attention, choose a manageable next step, and build routines at a pace that works for you.

## Local storage

NewLife saves data to SQLite through Drift in the app's local support directory. The starter screen lets you save one next step and erase stored data. The app has no server, accounts, sync, analytics, or remote crash reporting.

Android backup and transfer rules exclude the database folder. On iOS and macOS, NewLife marks the folder for exclusion before opening the database. System or third-party backup tools on Linux and Windows may still copy app files according to their settings.

## Development

The project targets Android, iOS, Linux, macOS, and Windows. Install the stable Flutter SDK and the build tools for your target platform. Dependency setup may require an internet connection. Once installed, the app works offline.

```sh
flutter pub get
flutter run
flutter analyze
flutter test
```

After changing the database schema, regenerate Drift code with `dart run build_runner build`.
