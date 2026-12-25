// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get errorNoInternet => 'No internet. Please try again.';

  @override
  String get errorNotLoggedIn => 'Please log in again.';

  @override
  String get errorNotFound => 'We could not find this.';

  @override
  String get errorNoPermission => 'You do not have permission to do this.';

  @override
  String get errorBadInput => 'Please check what you typed.';

  @override
  String get errorTooManyTries => 'Too many tries. Please wait a moment.';

  @override
  String get errorServer => 'Server problem. Try again later.';

  @override
  String get errorWrongLogin => 'Email or password is wrong.';

  @override
  String get errorEmailInUse => 'This email already has an account.';

  @override
  String get errorWeakPassword => 'Please use a stronger password.';

  @override
  String get errorWrongCode => 'This code is wrong or too old.';

  @override
  String get errorOtherLoginMethod =>
      'You used another way to log in before. Please use that one.';

  @override
  String get errorAccountDisabled => 'This account is turned off.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get errorCrash =>
      'Something went wrong. Please go back and try again.';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get startTitle => 'It works';

  @override
  String get startBody => 'Add your first feature in lib/features/';
}
