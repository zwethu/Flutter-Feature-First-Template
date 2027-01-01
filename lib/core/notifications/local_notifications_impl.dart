import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../utils/platform_helper.dart';
import 'local_notifications.dart';

class LocalNotificationsImpl implements LocalNotifications {
  LocalNotificationsImpl(this._plugin);

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'general',
      'General',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  final FlutterLocalNotificationsPlugin _plugin;

  static bool get _isSupported =>
      PlatformHelper.isAndroid || PlatformHelper.isIOS;

  @override
  Future<void> init({required void Function(String? route) onTap}) async {
    if (!_isSupported) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // We ask for permission later, with requestPermission.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) => onTap(response.payload),
    );

    // The tap that opened the app does not call the function above.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      onTap(launch?.notificationResponse?.payload);
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (PlatformHelper.isAndroid) {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (PlatformHelper.isIOS) {
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }
    return false;
  }

  @override
  Future<void> show({
    required int id,
    required String title,
    String? body,
    String? route,
  }) async {
    if (!_isSupported) return;
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _details,
      payload: route,
    );
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required DateTime at,
    String? body,
    String? route,
  }) async {
    if (!_isSupported) return;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      // The same moment written as UTC, so we need no time zone list.
      scheduledDate: tz.TZDateTime.from(at, tz.UTC),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: route,
    );
  }

  @override
  Future<void> cancel(int id) async {
    if (!_isSupported) return;
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> cancelAll() async {
    if (!_isSupported) return;
    await _plugin.cancelAll();
  }
}
