import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet. Please try again.'**
  String get errorNoInternet;

  /// No description provided for @errorNotLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'Please log in again.'**
  String get errorNotLoggedIn;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'We could not find this.'**
  String get errorNotFound;

  /// No description provided for @errorNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to do this.'**
  String get errorNoPermission;

  /// No description provided for @errorBadInput.
  ///
  /// In en, this message translates to:
  /// **'Please check what you typed.'**
  String get errorBadInput;

  /// No description provided for @errorTooManyTries.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Please wait a moment.'**
  String get errorTooManyTries;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server problem. Try again later.'**
  String get errorServer;

  /// No description provided for @errorWrongLogin.
  ///
  /// In en, this message translates to:
  /// **'Email or password is wrong.'**
  String get errorWrongLogin;

  /// No description provided for @errorEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email already has an account.'**
  String get errorEmailInUse;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Please use a stronger password.'**
  String get errorWeakPassword;

  /// No description provided for @errorWrongCode.
  ///
  /// In en, this message translates to:
  /// **'This code is wrong or too old.'**
  String get errorWrongCode;

  /// No description provided for @errorOtherLoginMethod.
  ///
  /// In en, this message translates to:
  /// **'You used another way to log in before. Please use that one.'**
  String get errorOtherLoginMethod;

  /// No description provided for @errorAccountDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account is turned off.'**
  String get errorAccountDisabled;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @errorCrash.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please go back and try again.'**
  String get errorCrash;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @buttonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get buttonSave;

  /// No description provided for @buttonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get buttonCancel;

  /// No description provided for @buttonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get buttonDelete;

  /// No description provided for @buttonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get buttonTryAgain;

  /// No description provided for @featureTitle.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get featureTitle;

  /// No description provided for @featureEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get featureEmpty;

  /// No description provided for @featureNoTitle.
  ///
  /// In en, this message translates to:
  /// **'No title'**
  String get featureNoTitle;

  /// No description provided for @featureAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get featureAdd;

  /// No description provided for @featureEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get featureEdit;

  /// No description provided for @featureTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get featureTitleLabel;

  /// No description provided for @featureDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this?'**
  String get featureDeleteQuestion;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Open the example'**
  String get startButton;

  /// No description provided for @startTitle.
  ///
  /// In en, this message translates to:
  /// **'It works'**
  String get startTitle;

  /// No description provided for @startBody.
  ///
  /// In en, this message translates to:
  /// **'Add your first feature in lib/features/'**
  String get startBody;

  /// No description provided for @authEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authEmail;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get authLogIn;

  /// No description provided for @authSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get authSignUp;

  /// No description provided for @authLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get authLogOut;

  /// No description provided for @authNewHere.
  ///
  /// In en, this message translates to:
  /// **'New here? Sign up'**
  String get authNewHere;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I have an account'**
  String get authHaveAccount;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authResetSent.
  ///
  /// In en, this message translates to:
  /// **'If this email has an account, we sent a link to it.'**
  String get authResetSent;

  /// No description provided for @authDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get authDeleteAccount;

  /// No description provided for @authDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete your account? You can not undo this.'**
  String get authDeleteQuestion;

  /// No description provided for @startFirebaseOff.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not set up. See README.md.'**
  String get startFirebaseOff;

  /// No description provided for @updateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update the app'**
  String get updateTitle;

  /// No description provided for @updateRequired.
  ///
  /// In en, this message translates to:
  /// **'This version is too old. Please update to continue.'**
  String get updateRequired;

  /// No description provided for @updateOptional.
  ///
  /// In en, this message translates to:
  /// **'A new version is ready.'**
  String get updateOptional;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
