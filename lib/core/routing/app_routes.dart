/// All page paths.
abstract final class AppRoutes {
  static const String start = '/';
  static const String login = '/login';
  static const String feature = '/feature';

  /// A notification can open only these pages.
  static const Set<String> fromNotification = {start, feature};
}
