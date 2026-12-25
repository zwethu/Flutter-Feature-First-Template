import 'package:flutter/foundation.dart';

/// Tells which platform the app runs on. Also works on web.
abstract final class PlatformHelper {
  static bool get isWeb => kIsWeb;

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
}
