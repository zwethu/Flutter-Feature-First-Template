import 'dart:developer';

import 'local_notifications.dart';
import 'notification_route.dart';
import 'push_notifications.dart';

/// Starts the notifications. Call once from main.dart.
abstract final class AppNotifications {
  /// [push] is null when Firebase is off.
  /// [openPage] gets only pages from `AppRoutes.fromNotification`.
  static Future<void> setup({
    required LocalNotifications local,
    required PushNotifications? push,
    required void Function(String route) openPage,
  }) async {
    void onTap(String? value) {
      final route = NotificationRoute.from(value);
      if (route != null) openPage(route);
    }

    // A problem with notifications must not stop the app.
    try {
      await local.init(onTap: onTap);
      await push?.start(onTap: onTap);
    } on Exception catch (error, stack) {
      log('Notifications not started', error: error, stackTrace: stack);
    }
  }
}
