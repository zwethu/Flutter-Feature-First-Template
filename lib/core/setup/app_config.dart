import 'package:flutter/foundation.dart';

/// Settings you can change when you run the app.
abstract final class AppConfig {
  /// Debug uses mock data. Release uses the real backend.
  static const bool useMock =
      bool.fromEnvironment('USE_MOCK', defaultValue: !kReleaseMode);

  /// Off until you add your own Firebase project.
  static const bool useFirebase = bool.fromEnvironment('USE_FIREBASE');

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://api.example.com',
  );
}
