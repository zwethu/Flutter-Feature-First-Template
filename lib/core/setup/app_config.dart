/// Settings you can change when you run the app.
abstract final class AppConfig {
  /// Off until you add your own Firebase project.
  static const bool useFirebase = bool.fromEnvironment('USE_FIREBASE');

  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://api.example.com',
  );
}
