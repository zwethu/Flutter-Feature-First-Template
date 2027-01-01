import 'app_routes.dart';

/// Which page the user may see.
abstract final class AuthRedirect {
  /// Returns the page to go to, or null to stay.
  static String? to({required bool isLoggedIn, required String location}) {
    final isLoginPage = location == AppRoutes.login;
    if (!isLoggedIn) return isLoginPage ? null : AppRoutes.login;
    return isLoginPage ? AppRoutes.start : null;
  }
}
