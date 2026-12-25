import 'package:firebase_auth/firebase_auth.dart';

import 'app_exception.dart';

/// Turns a [FirebaseAuthException] into our [AppException].
///
/// Use it in a Firebase auth service:
/// ```dart
/// on FirebaseAuthException catch (e) {
///   throw FirebaseAuthError.from(e);
/// }
/// ```
/// The codes come from the docs of the firebase_auth package.
abstract final class FirebaseAuthError {
  static AppException from(FirebaseAuthException error) {
    final type = switch (error.code) {
      // Same type on purpose. A different message for each one would tell
      // a stranger which emails have an account.
      // New Firebase projects send only invalid-credential.
      'invalid-credential' ||
      'invalid-login-credentials' ||
      'wrong-password' ||
      'user-not-found' =>
        AppErrorType.wrongLogin,
      'email-already-in-use' => AppErrorType.emailInUse,
      'account-exists-with-different-credential' =>
        AppErrorType.otherLoginMethod,
      'weak-password' => AppErrorType.weakPassword,
      'user-disabled' => AppErrorType.accountDisabled,

      // Codes from an email link or an SMS.
      'expired-action-code' ||
      'invalid-action-code' ||
      'invalid-verification-code' ||
      'invalid-verification-id' =>
        AppErrorType.wrongCode,

      'invalid-email' || 'invalid-password' => AppErrorType.badInput,
      'too-many-requests' => AppErrorType.tooManyTries,
      'network-request-failed' => AppErrorType.noInternet,
      'user-token-expired' ||
      'requires-recent-login' =>
        AppErrorType.notLoggedIn,

      // For example operation-not-allowed: we forgot to turn on a login
      // method in the Firebase console. The user can not fix this.
      _ => AppErrorType.unknown,
    };
    return AppException(type, error);
  }
}
