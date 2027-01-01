import '../routing/app_routes.dart';

/// Checks the page that a notification asks for.
///
/// The text comes from outside the app, so we open only pages we know.
abstract final class NotificationRoute {
  static String? from(Object? value) =>
      value is String && AppRoutes.fromNotification.contains(value)
          ? value
          : null;
}
