import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

import 'app_config.dart';

/// Starts Firebase and sends crashes to Crashlytics.
///
/// It does nothing until you turn on [AppConfig.useFirebase], so this repo
/// runs without a Firebase project.
abstract final class AppFirebase {
  static bool _canReport = false;

  static Future<void> setup() async {
    if (!AppConfig.useFirebase) {
      debugPrint(
        'Firebase is off: no login, push or Crashlytics. '
        'See "Firebase setup" in README.md.',
      );
      return;
    }

    // After `flutterfire configure`, pass the options here:
    // options: DefaultFirebaseOptions.currentPlatform
    await Firebase.initializeApp();

    // Crashlytics does not work on web.
    if (kIsWeb) return;

    // Only release builds report crashes. In debug and profile, Crashlytics
    // is off, and we do not even save the crash on the phone.
    await FirebaseCrashlytics.instance
        .setCrashlyticsCollectionEnabled(kReleaseMode);
    _canReport = kReleaseMode;
  }

  static void reportCrash(Object error, StackTrace? stack) {
    if (!_canReport) return;
    FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      fatal: true,
      printDetails: false, // AppErrorHandler already prints it.
    );
  }
}
