/// Notifications from a server, with Firebase Cloud Messaging.
///
/// Only when `AppConfig.useFirebase` is on. Android and iOS only.
///
/// To open a page on tap, the server sends the data `route`, for example
/// `/feature`.
abstract interface class PushNotifications {
  /// Call once when the app starts.
  Future<void> start({required void Function(String? route) onTap});

  /// Asks the user. Call it when the user understands why, not at the start.
  Future<bool> requestPermission();

  /// The address of this phone. Your server needs it to send a notification.
  /// Null when we can not get it.
  Future<String?> getToken();

  /// A new token. Send it to your server again.
  Stream<String> get tokenChanges;

  /// Call on logout, so this phone gets no more messages for the old user.
  Future<void> deleteToken();
}
