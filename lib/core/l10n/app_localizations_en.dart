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
  String get buttonSave => 'Save';

  @override
  String get buttonCancel => 'Cancel';

  @override
  String get buttonDelete => 'Delete';

  @override
  String get buttonTryAgain => 'Try again';

  @override
  String get featureTitle => 'Features';

  @override
  String get featureEmpty => 'Nothing here yet.';

  @override
  String get featureNoTitle => 'No title';

  @override
  String get featureAdd => 'Add';

  @override
  String get featureEdit => 'Edit';

  @override
  String get featureTitleLabel => 'Title';

  @override
  String get featureDeleteQuestion => 'Delete this?';

  @override
  String get startButton => 'Open the example';

  @override
  String get startTitle => 'It works';

  @override
  String get startBody => 'Add your first feature in lib/features/';

  @override
  String get authEmail => 'Email';

  @override
  String get authPassword => 'Password';

  @override
  String get authLogIn => 'Log in';

  @override
  String get authSignUp => 'Sign up';

  @override
  String get authLogOut => 'Log out';

  @override
  String get authNewHere => 'New here? Sign up';

  @override
  String get authHaveAccount => 'I have an account';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authResetSent =>
      'If this email has an account, we sent a link to it.';

  @override
  String get authDeleteAccount => 'Delete account';

  @override
  String get authDeleteQuestion =>
      'Delete your account? You can not undo this.';

  @override
  String get startFirebaseOff => 'Firebase is not set up. See README.md.';

  @override
  String get updateTitle => 'Update the app';

  @override
  String get updateRequired =>
      'This version is too old. Please update to continue.';

  @override
  String get updateOptional => 'A new version is ready.';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateLater => 'Later';
}
