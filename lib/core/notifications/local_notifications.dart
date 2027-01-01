/// Notifications that the app itself makes. No server.
///
/// They work on Android and iOS. On other platforms these methods do nothing.
abstract interface class LocalNotifications {
  /// Call once when the app starts. [onTap] gets the `route` of the
  /// notification that the user tapped, also when the tap opened the app.
  Future<void> init({required void Function(String? route) onTap});

  /// Asks the user. Call it when the user understands why, not at the start.
  Future<bool> requestPermission();

  Future<void> show({
    required int id,
    required String title,
    String? body,
    String? route,
  });

  /// [at] must be in the future. The phone can show it some minutes late,
  /// so we do not need the "exact alarm" permission.
  Future<void> schedule({
    required int id,
    required String title,
    required DateTime at,
    String? body,
    String? route,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();
}
