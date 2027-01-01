import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../utils/platform_helper.dart';
import 'local_notifications.dart';
import 'push_notifications.dart';

/// This uses the FCM token. `firebase_messaging` calls it old and has a newer
/// way (`register` and `onRegistered`), but that needs extra setup in the
/// Android and iOS files. Change this class when you move to it.
class PushNotificationsImpl implements PushNotifications {
  PushNotificationsImpl({
    required FirebaseMessaging messaging,
    required LocalNotifications local,
  })  : _messaging = messaging,
        _local = local;

  final FirebaseMessaging _messaging;
  final LocalNotifications _local;

  static bool get _isSupported =>
      PlatformHelper.isAndroid || PlatformHelper.isIOS;

  @override
  Future<void> start({required void Function(String? route) onTap}) async {
    if (!_isSupported) return;

    // While the app is open: iOS can show the message itself, Android can
    // not, so there we show it as a local notification.
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    FirebaseMessaging.onMessage.listen(_showOnAndroid);

    // A tap while the app is in the background, or closed.
    FirebaseMessaging.onMessageOpenedApp.listen((m) => onTap(_routeOf(m)));
    final first = await _messaging.getInitialMessage();
    if (first != null) onTap(_routeOf(first));
  }

  Future<void> _showOnAndroid(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title;
    if (!PlatformHelper.isAndroid || title == null) return;
    await _local.show(
      id: message.hashCode & 0x7fffffff,
      title: title,
      body: notification?.body,
      route: _routeOf(message),
    );
  }

  @override
  Future<bool> requestPermission() async {
    if (!_isSupported) return false;
    final settings = await _messaging.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getToken() async {
    if (!_isSupported) return null;
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } on Exception catch (error) {
      log('No push token', error: error);
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenChanges => _messaging.onTokenRefresh;

  @override
  Future<void> deleteToken() async {
    if (!_isSupported) return;
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } on Exception catch (error) {
      // For example, no internet. Logout must still work.
      log('Push token not deleted', error: error);
    }
  }

  static String? _routeOf(RemoteMessage message) =>
      message.data['route']?.toString();
}
