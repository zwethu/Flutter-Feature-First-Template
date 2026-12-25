import 'package:connectivity_plus/connectivity_plus.dart';

/// Knows if the phone has Wi-Fi or mobile data.
///
/// It can not see if the internet really works, for example on a hotel Wi-Fi
/// with a login page. So never use it to stop a backend call. Just try the
/// call, and handle `noInternet`.
class InternetChecker {
  const InternetChecker(this._connectivity);

  final Connectivity _connectivity;

  /// For example, to show an "offline" bar.
  Future<bool> get isOnline async =>
      _isOnline(await _connectivity.checkConnectivity());

  /// Every time the phone goes online. Some phones also send it one time at
  /// the start, so it must be OK to do the work two times.
  Stream<void> get onBack {
    var wasOnline = false;
    return _connectivity.onConnectivityChanged.where((connections) {
      final isBack = !wasOnline && _isOnline(connections);
      wasOnline = _isOnline(connections);
      return isBack;
    });
  }

  static bool _isOnline(List<ConnectivityResult> connections) =>
      connections.any((connection) => connection != ConnectivityResult.none);
}
