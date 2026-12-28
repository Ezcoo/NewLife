# NewLife

NewLife is a cross-platform app for people who are going through a difficult time and want help getting back on track.

The goal is to make it easier to figure out what needs attention, choose a manageable next step, and build routines at a pace that works for you.

## Local storage

NewLife saves data to SQLite through Drift in the app's local support directory. Add activities you would be comfortable trying, optionally check in about your capacity, and get one suggestion at a time. Feedback about benefit, effort, and difficulty getting started helps rank future suggestions. You can pause suggestions for the day, pause individual options, and erase your options, check-ins, and feedback. The app has no server, accounts, sync, analytics, or remote crash reporting.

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

### Preview statistics with demo data

Run `flutter run -t lib/demo.dart` and open **Tilastot**. The demo creates its own SQLite database at `new_life_demo/newlife_demo.sqlite` inside the app support directory. It seeds 30 days of sample data on first launch and stores later tester changes in the same file. On Windows, build the demo with `flutter build windows --release -t lib/demo.dart`.

To preview a fresh 30-day sample without changing an existing demo database, run `flutter run -t lib/demo.dart --dart-define=NEWLIFE_FRESH_DEMO=true`. This preview runs in memory and resets on each launch.

To try the preparation flow in the demo, open **Vie roskat ulos** for a saved shower suggestion. In **Syö ateria**, tap **Mikä helpottaisi aloittamista?** to see a suggested rest based on the sample history. The examples are added once to existing demo databases as well.

For direct SQLite inspection or sharing, use [demo/newlife_demo.sqlite](demo/newlife_demo.sqlite). The snapshot contains 30 days of synthetic check-ins and action history.

## Localization

Finnish is the first supported language and the fallback. Edit `lib/l10n/app_fi.arb` for Finnish copy. To add a language, add an `app_<locale>.arb` file with the same message keys, list the locale in the iOS and macOS bundle metadata, and run `flutter gen-l10n`.
