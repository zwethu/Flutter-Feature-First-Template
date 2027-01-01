# flutter_feature_first_template

A Flutter template repo with a feature-first folder structure, already made for you. Copy it and start building.

## What is ready

- Feature-first folders with an offline-first example feature
- State examples for Riverpod, Provider and Bloc
- Light and dark theme, and texts ready for more languages
- Saving on the phone with Hive, and HTTP calls to your backend
- Local notifications
- With Firebase: login, account deletion, push notifications, version update and Crashlytics

> **Firebase is not set up yet.** The app runs without it, but the Firebase
> features above are off until you do [Firebase setup](#firebase-setup).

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
    notifications/  local and push notifications
    update/      ask users to update the app
    l10n/        all texts, one file for each language
    utils/       small helpers that know nothing about any feature
    reusable_widgets/  used by many features, like a message box
  features/
    auth/        login with Firebase (optional)
    feature/     the example to copy
test/            tests
```

## Firebase setup

You need your own Firebase project. No Firebase files are in this repo.

1. Make a project in the [Firebase console](https://console.firebase.google.com).
2. Install the tools: `npm install -g firebase-tools`, then `firebase login`,
   then `dart pub global activate flutterfire_cli`.
3. Do [Start](#start) first, then run `flutterfire configure` in this folder.
4. In `lib/core/setup/app_firebase.dart`, pass
   `DefaultFirebaseOptions.currentPlatform` to `Firebase.initializeApp`.
5. In the console, turn on Authentication > Sign-in method > Email/Password.
6. Run with this flag. Use it for your release build too:

```
flutter run --dart-define=USE_FIREBASE=true
```

Crashes go online only from release builds. Crashlytics does not work on web.

### No Firebase in your app?

Delete `features/auth/`, `core/update/`, the `push_notifications` files,
`app_firebase.dart`, `firebase_auth_error.dart`, `auth_redirect.dart` and their
tests. Remove the lines that use them, then run:

```
flutter pub remove firebase_core firebase_auth firebase_crashlytics firebase_messaging firebase_remote_config
flutter analyze
```

`flutter analyze` shows what is left to remove.

## Login

Email and password with Firebase: sign up, log in, log out, reset password and
delete account. Delete removes the Firebase account and the data on the phone.
Data on your own backend or database stays, so delete that on your server.
It works only when Firebase is on. See [Firebase setup](#firebase-setup).

To use your own backend, write a class that implements `AuthService`, and
register it in `app_locator.dart`.

No login in your app? Delete `features/auth/`, `auth_redirect.dart` and their
tests, and remove the auth lines in `app_locator.dart` and `app_router.dart`.

Logout deletes the saved data on the phone. Changes that were not sent are lost.
This happens only with the logout button, not when Firebase ends a login itself.

## Notifications

Local notifications:

```dart
final notifications = AppLocator.get<LocalNotifications>(); // in AppRouter
await notifications.requestPermission();
await notifications.schedule(
  id: 1,
  title: 'Drink water',
  at: DateTime.now().add(const Duration(hours: 1)),
  route: AppRoutes.feature, // opens on tap
);
```

Push notifications work when Firebase is on. Call
`PushNotifications.requestPermission()`, then send `getToken()` to your server.
To test, send a message to that token from the Firebase console. To open a page
on tap, add the data `route` = `/feature`.

### Android setup (needed)

Without this, the Android build fails. In `android/app/build.gradle.kts`:

```kotlin
android {
    compileSdk = 37
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
```

In `AndroidManifest.xml`, so scheduled notifications work:

```xml
<!-- above <application -->
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>

<!-- inside <application -->
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
<receiver android:exported="false"
    android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
        <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
        <action android:name="android.intent.action.QUICKBOOT_POWERON" />
        <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
    </intent-filter>
</receiver>
```

### iOS setup

Push needs a paid Apple developer account. In Xcode, add "Push Notifications"
and "Background Modes > Remote notifications", and upload your APNs key to
Firebase.

## Version update

Asks users to update, using Firebase Remote Config. Android and iOS only, and
only when Firebase is on. The app checks once, each time it starts.

In the Firebase console, open Remote Config, add these text values and publish:

| Key | Example | Meaning |
|---|---|---|
| `min_version` | `1.0.0` | Older apps must update |
| `latest_version` | `1.2.0` | Older apps can update or choose "Later" |
| `android_store_url` | your Play Store link | Opened by "Update now" |
| `ios_store_url` | your App Store link | Opened by "Update now" |

The app version is `version:` in `pubspec.yaml`. Raise `min_version` only after
the new version is live in both stores. Without a store link, no internet or
Firebase off, the app opens normally.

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

## Tests

```
flutter analyze
flutter test
```
