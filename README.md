# flutter_feature_first_template

A Flutter template repo with a feature-first folder structure, already made for you. Copy it and start building.

## Start

```
flutter create . --org com.yourname --platforms=android,ios,web
flutter pub get
flutter run
```

The first command adds the android, ios and web folders. It keeps the files that are already here.

Change `com.yourname` to your own name. It becomes the app id. Google Play does not accept `com.example`, and you can not change the id after the release.

Then add this line in `android/app/src/main/AndroidManifest.xml`, above `<application`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Flutter adds it only for debug. Without it, the release app can have no internet.

## Folders

```
assets/          images, icons, logo, fonts, animations
lib/
  core/
    constants/   colors, text styles, sizes, theme, asset paths
    setup/       backend address, get_it, Firebase, theme and language
    routing/     all pages and their paths
    errors/      AppException, Result, Firebase login errors, crash handler
    network/     HTTP calls, and a check if the phone is online
    storage/     save data on the phone with Hive
    l10n/        all texts, one file for each language
    utils/       small helpers that know nothing about any feature
    reusable_widgets/  used by many features, like a message box
  features/      your features
```

## Theme and language

`AppSettings` holds what the user picked, and Hive saves it on the phone:

```dart
final settings = AppLocator.get<AppSettings>();
settings.setThemeMode(ThemeMode.dark); // light, dark or system
settings.setLocale(const Locale('en')); // null = language of the phone
```

To add a text, put it in `lib/core/l10n/app_en.arb` and use it:

```dart
Text(AppLocalizations.of(context).startTitle)
```

To add a language, copy `app_en.arb`, for example to `app_th.arb`. Change `@@locale` and the texts. Then run `flutter gen-l10n`.

Do not edit the `app_localizations*.dart` files. Flutter makes them.

## Save a model with Hive

1. Give the model a new `typeId`, and a `HiveField` number for each field. See `feature_model.dart`.
2. Run `dart run build_runner build`. It makes the `.g.dart` file.
3. Add `Hive.registerAdapter(...)` in `app_locator.dart`.

Never change or reuse a `HiveField` number after the app is released. Users would lose their saved data.

## App icon and splash screen

Put your logo in `assets/logo/logo.png` (1024 x 1024). Then run:

```
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Firebase and Crashlytics

The code is ready, but it is **off**. The app runs without a Firebase project.

To turn it on:

1. Run `flutterfire configure` with your own Firebase project.
2. In `lib/core/setup/app_firebase.dart`, pass `DefaultFirebaseOptions.currentPlatform` to `Firebase.initializeApp`.
3. Run or build with this flag:

```
flutter run --dart-define=USE_FIREBASE=true
```

Use the same flag for your release build. Without it, you get no crash reports.

Crashes go online only from release builds. Crashlytics does not work on web.

If you never need Firebase, delete `app_firebase.dart`, `firebase_auth_error.dart` and their tests, and remove `AppFirebase` from `main.dart`. Then run:

```
flutter pub remove firebase_core firebase_auth firebase_crashlytics
```

## Backend

Set the address of your backend when you run or build:

```
flutter run --dart-define=BASE_URL=https://api.example.com
```

The app works offline first, so your backend must do this:

- `GET /features?limit=20` gives the newest first. For the next page, the app
  also sends `after` (id) and `afterCreatedAt` (date) of the last item.
- `PUT /features/<id>` adds the model, or replaces it. The app makes the id.
- `DELETE /features/<id>` deletes it.

Do not put secret keys in `--dart-define`. People can read them from the built app.
