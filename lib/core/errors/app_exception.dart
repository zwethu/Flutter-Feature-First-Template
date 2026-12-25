import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';

enum AppErrorType {
  // General
  noInternet,
  notLoggedIn,
  notFound,
  noPermission,
  badInput,
  tooManyTries,
  server,

  // Login and sign up
  wrongLogin,
  emailInUse,
  weakPassword,
  wrongCode,
  otherLoginMethod,
  accountDisabled,

  unknown,
}

/// The only error type the app knows. Services turn Firebase and HTTP errors
/// into this.
class AppException implements Exception {
  const AppException(this.type, [this.cause]);

  final AppErrorType type;

  /// The real error, for developers. Never show it to the user.
  final Object? cause;

  /// The text to show the user, in the language of the app.
  String message(BuildContext context) {
    final texts = AppLocalizations.of(context);
    return switch (type) {
      AppErrorType.noInternet => texts.errorNoInternet,
      AppErrorType.notLoggedIn => texts.errorNotLoggedIn,
      AppErrorType.notFound => texts.errorNotFound,
      AppErrorType.noPermission => texts.errorNoPermission,
      AppErrorType.badInput => texts.errorBadInput,
      AppErrorType.tooManyTries => texts.errorTooManyTries,
      AppErrorType.server => texts.errorServer,
      AppErrorType.wrongLogin => texts.errorWrongLogin,
      AppErrorType.emailInUse => texts.errorEmailInUse,
      AppErrorType.weakPassword => texts.errorWeakPassword,
      AppErrorType.wrongCode => texts.errorWrongCode,
      AppErrorType.otherLoginMethod => texts.errorOtherLoginMethod,
      AppErrorType.accountDisabled => texts.errorAccountDisabled,
      AppErrorType.unknown => texts.errorUnknown,
    };
  }

  @override
  String toString() => 'AppException(${type.name}, cause: $cause)';
}
